import 'dart:convert';

import 'package:pix_facil/core/pix/crc16.dart';
import 'package:pix_facil/core/pix/pix_key_type.dart';
import 'package:pix_facil/core/pix/pix_key_validator.dart';
import 'package:pix_facil/core/pix/pix_payload_validator.dart';

/// Dados de entrada para construção de um BR Code Pix estático.
class PixPayloadRequest {
  const PixPayloadRequest({
    required this.pixKey,
    required this.keyType,
    required this.merchantName,
    required this.merchantCity,
    this.amountCents,
    this.txId,
    this.description,
  });

  final String pixKey;
  final PixKeyType keyType;
  final String merchantName;
  final String merchantCity;

  /// Valor em centavos inteiros. Quando nulo ou zero, gera QR estático sem valor fixo.
  final int? amountCents;

  /// Identificador de transação estática (alfanumérico até 25 chars ou `***`).
  final String? txId;

  /// Informação adicional opcional exibida no app do pagador (subcampo `26.02`).
  final String? description;
}

/// Exceção lançada quando o payload Pix não atende às regras do BCB/EMVCo.
class PixPayloadException implements Exception {
  const PixPayloadException(this.message);

  final String message;

  @override
  String toString() => 'PixPayloadException: $message';
}

/// Motor puro Dart de geração de BR Code Pix estático conforme padrão
/// EMVCo QRCPS-MPM e Manual de Padrões para Iniciação do Pix (BCB).
class PixPayloadBuilder {
  PixPayloadBuilder._();

  static const String _pixGui = 'br.gov.bcb.pix';
  static const String _payloadFormatIndicator = '01';
  static const String _merchantCategoryCode = '0000';
  static const String _currencyBrl = '986';
  static const String _countryCodeBr = 'BR';

  /// Gera e valida o payload completo do BR Code Pix estático (com CRC16).
  static String build(PixPayloadRequest request) {
    final String? keyError =
        PixKeyValidator.validate(request.keyType, request.pixKey);
    if (keyError != null) {
      throw PixPayloadException(keyError);
    }

    final String normalizedKey =
        PixKeyValidator.normalize(request.keyType, request.pixKey);

    final String merchantName = PixKeyValidator.sanitizeAscii(
      request.merchantName,
      maxLength: 25,
    );
    if (merchantName.isEmpty) {
      throw const PixPayloadException(
        'Nome do recebedor inválido para o padrão Pix.',
      );
    }

    final String merchantCity = PixKeyValidator.sanitizeAscii(
      request.merchantCity,
      maxLength: 15,
    );
    if (merchantCity.isEmpty) {
      throw const PixPayloadException(
        'Cidade do recebedor inválida para o padrão Pix.',
      );
    }

    if (request.amountCents != null && request.amountCents! < 0) {
      throw const PixPayloadException('O valor da cobrança não pode ser negativo.');
    }

    // Campo 26: Merchant Account Information (GUI + Chave + Info Adicional opcional)
    final String guiTlv = _tlv('00', _pixGui);
    final String keyTlv = _tlv('01', normalizedKey);

    String descriptionTlv = '';
    if (request.description != null && request.description!.trim().isNotEmpty) {
      // Campo 26 inteiro não pode ultrapassar 99 bytes no padrão EMVCo.
      final int usedLength =
          utf8.encode(guiTlv).length + utf8.encode(keyTlv).length;
      final int maxDescLength = 99 - usedLength - 4;
      if (maxDescLength > 0) {
        final String sanitizedDesc = PixKeyValidator.sanitizeAscii(
          request.description!,
          maxLength: maxDescLength,
        );
        if (sanitizedDesc.isNotEmpty) {
          descriptionTlv = _tlv('02', sanitizedDesc);
        }
      }
    }

    final String merchantAccountInfo = '$guiTlv$keyTlv$descriptionTlv';

    // Campo 62: Additional Data Field Template (Subcampo 05 = Reference Label / TXID)
    final String txId = PixKeyValidator.sanitizeTxId(request.txId);
    final String additionalData = _tlv('05', txId);

    final StringBuffer payload = StringBuffer()
      ..write(_tlv('00', _payloadFormatIndicator))
      ..write(_tlv('26', merchantAccountInfo))
      ..write(_tlv('52', _merchantCategoryCode))
      ..write(_tlv('53', _currencyBrl));

    if (request.amountCents != null && request.amountCents! > 0) {
      payload.write(_tlv('54', _formatAmountCents(request.amountCents!)));
    }

    payload
      ..write(_tlv('58', _countryCodeBr))
      ..write(_tlv('59', merchantName))
      ..write(_tlv('60', merchantCity))
      ..write(_tlv('62', additionalData))
      ..write('6304');

    final String partial = payload.toString();
    final String crc = Crc16.calculate(partial);
    final String fullPayload = '$partial$crc';

    // Regra de negócio: validar estrutura do BR Code e CRC antes de apresentar QR Code.
    final PixValidationResult validation =
        PixPayloadValidator.validate(fullPayload);
    if (!validation.isValid) {
      throw PixPayloadException(
        'Payload Pix inválido: ${validation.errors.join('; ')}',
      );
    }

    return fullPayload;
  }

  static String _formatAmountCents(int cents) {
    final int reais = cents ~/ 100;
    final int centavos = cents % 100;
    return '$reais.${centavos.toString().padLeft(2, '0')}';
  }

  static String _tlv(String id, String value) {
    final int length = utf8.encode(value).length;
    if (length > 99) {
      throw PixPayloadException(
        'Campo EMVCo $id excedeu o limite máximo de 99 bytes.',
      );
    }
    return '$id${length.toString().padLeft(2, '0')}$value';
  }
}
