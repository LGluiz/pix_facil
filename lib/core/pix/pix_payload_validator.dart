import 'package:pix_facil/core/pix/crc16.dart';

/// Resultado estruturado da validação de um BR Code Pix.
class PixValidationResult {
  const PixValidationResult({
    required this.isValid,
    this.errors = const <String>[],
    this.fields = const <String, String>{},
  });

  final bool isValid;
  final List<String> errors;
  final Map<String, String> fields;
}

/// Parser e validador estrutural + CRC16 de payloads BR Code Pix (EMVCo/BCB).
class PixPayloadValidator {
  PixPayloadValidator._();

  static PixValidationResult validate(String payload) {
    final List<String> errors = <String>[];

    if (payload.length < 20) {
      return const PixValidationResult(
        isValid: false,
        errors: ['Payload Pix muito curto.'],
      );
    }

    final Map<String, String>? rootFields = parseTlv(payload);
    if (rootFields == null) {
      return const PixValidationResult(
        isValid: false,
        errors: ['Estrutura TLV do BR Code inválida ou corrompida.'],
      );
    }

    // 00: Payload Format Indicator
    if (rootFields['00'] != '01') {
      errors.add('Campo 00 (Payload Format Indicator) deve ser "01".');
    }

    // 26: Merchant Account Information (Pix)
    final String? field26 = rootFields['26'];
    if (field26 == null || field26.isEmpty) {
      errors.add('Campo 26 (Merchant Account Information) ausente.');
    } else {
      final Map<String, String>? sub26 = parseTlv(field26);
      if (sub26 == null) {
        errors.add('Subestrutura TLV do campo 26 inválida.');
      } else {
        if ((sub26['00'] ?? '').toLowerCase() != 'br.gov.bcb.pix') {
          errors.add('GUI do campo 26.00 deve ser "br.gov.bcb.pix".');
        }
        if ((sub26['01'] ?? '').isEmpty) {
          errors.add('Chave Pix (campo 26.01) ausente.');
        }
      }
    }

    // 52: Merchant Category Code
    if ((rootFields['52'] ?? '').length != 4) {
      errors.add('Campo 52 (MCC) deve conter 4 dígitos.');
    }

    // 53: Transaction Currency (986 = BRL)
    if (rootFields['53'] != '986') {
      errors.add('Campo 53 (Moeda) deve ser "986" (BRL).');
    }

    // 54: Transaction Amount (opcional em QR estático; se presente, formato decimal válido)
    final String? amount = rootFields['54'];
    if (amount != null) {
      if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(amount)) {
        errors.add('Campo 54 (Valor) possui formato decimal inválido.');
      }
    }

    // 58: Country Code
    if (rootFields['58'] != 'BR') {
      errors.add('Campo 58 (País) deve ser "BR".');
    }

    // 59: Merchant Name
    final String? merchantName = rootFields['59'];
    if (merchantName == null || merchantName.isEmpty || merchantName.length > 25) {
      errors.add('Campo 59 (Nome do recebedor) inválido.');
    }

    // 60: Merchant City
    final String? merchantCity = rootFields['60'];
    if (merchantCity == null || merchantCity.isEmpty || merchantCity.length > 15) {
      errors.add('Campo 60 (Cidade) inválido.');
    }

    // 62: Additional Data Field Template
    final String? field62 = rootFields['62'];
    if (field62 == null || field62.isEmpty) {
      errors.add('Campo 62 (Dados adicionais / TXID) ausente.');
    } else {
      final Map<String, String>? sub62 = parseTlv(field62);
      if (sub62 == null || (sub62['05'] ?? '').isEmpty) {
        errors.add('Identificador da transação (campo 62.05) ausente.');
      }
    }

    // 63: CRC16 (deve ser o último campo com 4 caracteres hexadecimais)
    final String? crc = rootFields['63'];
    if (crc == null || crc.length != 4 || !payload.endsWith('6304$crc')) {
      errors.add('Campo 63 (CRC16) ausente ou mal posicionado.');
    } else {
      final String bodyForCrc = payload.substring(0, payload.length - 4);
      final String expectedCrc = Crc16.calculate(bodyForCrc);
      if (crc.toUpperCase() != expectedCrc) {
        errors.add(
          'CRC16 inválido (encontrado: $crc, esperado: $expectedCrc).',
        );
      }
    }

    return PixValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      fields: rootFields,
    );
  }

  /// Faz o parse de uma sequência TLV EMVCo (`ID[2] + LEN[2] + VALUE[LEN]`).
  static Map<String, String>? parseTlv(String raw) {
    final Map<String, String> result = <String, String>{};
    int index = 0;

    while (index < raw.length) {
      if (index + 4 > raw.length) return null;
      final String id = raw.substring(index, index + 2);
      final String lenStr = raw.substring(index + 2, index + 4);
      final int? length = int.tryParse(lenStr);
      if (length == null || length < 0) return null;

      final int valueStart = index + 4;
      final int valueEnd = valueStart + length;
      if (valueEnd > raw.length) return null;

      result[id] = raw.substring(valueStart, valueEnd);
      index = valueEnd;
    }

    return result;
  }
}
