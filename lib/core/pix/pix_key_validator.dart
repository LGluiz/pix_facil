import 'package:pix_facil/core/pix/pix_key_type.dart';

/// Validação e normalização de chaves Pix e textos ASCII para o padrão BR Code.
class PixKeyValidator {
  PixKeyValidator._();

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9](?:[a-zA-Z0-9._%+\-]*[a-zA-Z0-9])?@[a-zA-Z0-9](?:[a-zA-Z0-9\-]*[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9\-]*[a-zA-Z0-9])?)+$',
  );

  static final RegExp _hex32Regex = RegExp(r'^[0-9a-f]{32}$');

  static final RegExp _uuidRegex = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  );

  /// DDDs oficiais válidos da ANATEL no Brasil.
  static const Set<int> _validBrazilianDdds = <int>{
    11, 12, 13, 14, 15, 16, 17, 18, 19,
    21, 22, 24, 27, 28,
    31, 32, 33, 34, 35, 37, 38,
    41, 42, 43, 44, 45, 46, 47, 48, 49,
    51, 53, 54, 55,
    61, 62, 63, 64, 65, 66, 67, 68, 69,
    71, 73, 74, 75, 77, 79,
    81, 82, 83, 84, 85, 86, 87, 88, 89,
    91, 92, 93, 94, 95, 96, 97, 98, 99,
  };

  /// Normaliza a chave Pix para o formato aceito no payload EMVCo/BCB.
  static String normalize(PixKeyType type, String rawKey) {
    final String trimmed = rawKey.trim();
    switch (type) {
      case PixKeyType.cpf:
      case PixKeyType.cnpj:
        return _onlyDigits(trimmed);
      case PixKeyType.phone:
        final String digits = _onlyDigits(trimmed);
        if (digits.isEmpty) return '';
        if (trimmed.startsWith('+')) {
          return '+$digits';
        }
        if ((digits.length == 12 || digits.length == 13) &&
            digits.startsWith('55')) {
          return '+$digits';
        }
        if (digits.length == 10 || digits.length == 11) {
          return '+55$digits';
        }
        return '+$digits';
      case PixKeyType.email:
        return trimmed.toLowerCase();
      case PixKeyType.random:
        final String lower = trimmed.toLowerCase();
        // Aceita 32 caracteres hexadecimais puros ou 36 com hífens e normaliza para UUID oficial do BCB.
        final String hexOnly = lower.replaceAll('-', '');
        if (_hex32Regex.hasMatch(hexOnly)) {
          return '${hexOnly.substring(0, 8)}-${hexOnly.substring(8, 12)}-'
              '${hexOnly.substring(12, 16)}-${hexOnly.substring(16, 20)}-'
              '${hexOnly.substring(20, 32)}';
        }
        return lower;
    }
  }

  /// Valida uma chave Pix e retorna mensagem de erro amigável ou `null` se válida.
  static String? validate(PixKeyType type, String rawKey) {
    final String normalized = normalize(type, rawKey);
    if (normalized.isEmpty) {
      return 'Informe a chave Pix';
    }

    switch (type) {
      case PixKeyType.cpf:
        if (!isValidCpf(normalized)) {
          return 'CPF inválido. Informe um CPF verdadeiro de 11 dígitos.';
        }
        return null;
      case PixKeyType.cnpj:
        if (!isValidCnpj(normalized)) {
          return 'CNPJ inválido. Informe um CNPJ verdadeiro de 14 dígitos.';
        }
        return null;
      case PixKeyType.phone:
        if (!isValidPhone(normalized)) {
          return 'Telefone inválido. Use DDD válido + número (ex: (11) 99999-9999).';
        }
        return null;
      case PixKeyType.email:
        if (!isValidEmail(normalized)) {
          return 'Informe um e-mail válido (ex: nome@dominio.com).';
        }
        return null;
      case PixKeyType.random:
        if (!_uuidRegex.hasMatch(normalized)) {
          return 'Chave aleatória deve ter 32 caracteres hexadecimais (0-9, a-f).';
        }
        return null;
    }
  }

  /// Valida dígitos verificadores reais de CPF (módulo 11).
  static bool isValidCpf(String input) {
    final String digits = _onlyDigits(input);
    if (digits.length != 11) return false;
    if (RegExp(r'^(\d)\1{10}$').hasMatch(digits)) return false;

    int sum1 = 0;
    for (int i = 0; i < 9; i++) {
      sum1 += int.parse(digits[i]) * (10 - i);
    }
    int check1 = (sum1 * 10) % 11;
    if (check1 == 10) check1 = 0;
    if (check1 != int.parse(digits[9])) return false;

    int sum2 = 0;
    for (int i = 0; i < 10; i++) {
      sum2 += int.parse(digits[i]) * (11 - i);
    }
    int check2 = (sum2 * 10) % 11;
    if (check2 == 10) check2 = 0;
    return check2 == int.parse(digits[10]);
  }

  /// Valida dígitos verificadores reais de CNPJ (módulo 11).
  static bool isValidCnpj(String input) {
    final String digits = _onlyDigits(input);
    if (digits.length != 14) return false;
    if (RegExp(r'^(\d)\1{13}$').hasMatch(digits)) return false;

    const List<int> weights1 = <int>[5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
    const List<int> weights2 = <int>[6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];

    int sum1 = 0;
    for (int i = 0; i < 12; i++) {
      sum1 += int.parse(digits[i]) * weights1[i];
    }
    final int rem1 = sum1 % 11;
    final int check1 = rem1 < 2 ? 0 : 11 - rem1;
    if (check1 != int.parse(digits[12])) return false;

    int sum2 = 0;
    for (int i = 0; i < 13; i++) {
      sum2 += int.parse(digits[i]) * weights2[i];
    }
    final int rem2 = sum2 % 11;
    final int check2 = rem2 < 2 ? 0 : 11 - rem2;
    return check2 == int.parse(digits[13]);
  }

  /// Valida telefone em formato E.164 (para Brasil `+55`, valida DDD ANATEL e 9º dígito).
  static bool isValidPhone(String input) {
    final String normalized = normalize(PixKeyType.phone, input);
    if (!RegExp(r'^\+[1-9][0-9]{10,14}$').hasMatch(normalized)) {
      return false;
    }

    if (normalized.startsWith('+55')) {
      final String local = normalized.substring(3);
      if (local.length != 10 && local.length != 11) return false;

      final int? ddd = int.tryParse(local.substring(0, 2));
      if (ddd == null || !_validBrazilianDdds.contains(ddd)) return false;

      final String number = local.substring(2);
      if (RegExp(r'^(\d)\1+$').hasMatch(number)) return false;

      if (number.length == 9 && !number.startsWith('9')) {
        return false;
      }
      if (number.length == 8 &&
          (number.startsWith('0') || number.startsWith('1'))) {
        return false;
      }
    }
    return true;
  }

  /// Valida e-mail no padrão Pix (até 77 chars, sem espaços ou pontos consecutivos).
  static bool isValidEmail(String input) {
    final String email = input.trim().toLowerCase();
    if (email.isEmpty || email.length > 77) return false;
    if (email.contains('..') || email.contains(' ')) return false;
    if (!_emailRegex.hasMatch(email)) return false;
    final List<String> parts = email.split('@');
    if (parts.length != 2) return false;
    final String tld = parts[1].split('.').last;
    return tld.length >= 2 && RegExp(r'^[a-z]+$').hasMatch(tld);
  }

  /// Remove acentos e caracteres fora do ASCII imprimível para compatibilidade
  /// com leitores bancários de BR Code.
  static String sanitizeAscii(
    String input, {
    required int maxLength,
    bool uppercase = false,
  }) {
    const String accented =
        'ÁÀÂÃÄÅáàâãäåÉÈÊËéèêëÍÌÎÏíìîïÓÒÔÕÖóòôõöÚÙÛÜúùûüÇçÑñÝýÿ';
    const String plain =
        'AAAAAAaaaaaaEEEEeeeeIIIIiiiiOOOOOoooooUUUUuuuuCcNnYyy';

    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < input.length; i++) {
      final String ch = input[i];
      final int idx = accented.indexOf(ch);
      if (idx >= 0) {
        buffer.write(plain[idx]);
      } else {
        final int code = ch.codeUnitAt(0);
        if (code >= 32 && code <= 126) {
          buffer.write(ch);
        }
      }
    }

    String result = buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
    if (uppercase) {
      result = result.toUpperCase();
    }
    if (result.length > maxLength) {
      result = result.substring(0, maxLength).trim();
    }
    return result;
  }

  /// Sanitiza o TXID (identificador da transação): apenas alfanumérico ou `***`.
  static String sanitizeTxId(String? txId) {
    if (txId == null || txId.trim().isEmpty || txId.trim() == '***') {
      return '***';
    }
    final String cleaned = txId.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    if (cleaned.isEmpty) return '***';
    return cleaned.length > 25 ? cleaned.substring(0, 25) : cleaned;
  }

  /// Formata a chave para exibição amigável na interface.
  static String formatForDisplay(PixKeyType type, String key) {
    final String normalized = normalize(type, key);
    switch (type) {
      case PixKeyType.cpf:
        if (normalized.length == 11) {
          return '${normalized.substring(0, 3)}.${normalized.substring(3, 6)}.'
              '${normalized.substring(6, 9)}-${normalized.substring(9)}';
        }
        return key;
      case PixKeyType.cnpj:
        if (normalized.length == 14) {
          return '${normalized.substring(0, 2)}.${normalized.substring(2, 5)}.'
              '${normalized.substring(5, 8)}/${normalized.substring(8, 12)}-'
              '${normalized.substring(12)}';
        }
        return key;
      case PixKeyType.phone:
        if (normalized.startsWith('+55') && normalized.length == 14) {
          final String ddd = normalized.substring(3, 5);
          final String p1 = normalized.substring(5, 10);
          final String p2 = normalized.substring(10);
          return '($ddd) $p1-$p2';
        }
        if (normalized.startsWith('+55') && normalized.length == 13) {
          final String ddd = normalized.substring(3, 5);
          final String p1 = normalized.substring(5, 9);
          final String p2 = normalized.substring(9);
          return '($ddd) $p1-$p2';
        }
        return normalized;
      case PixKeyType.email:
      case PixKeyType.random:
        return normalized;
    }
  }

  static String _onlyDigits(String value) {
    return value.replaceAll(RegExp(r'[^0-9]'), '');
  }
}
