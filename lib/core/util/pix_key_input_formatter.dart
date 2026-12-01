import 'package:flutter/services.dart';
import 'package:pix_facil/core/pix/pix_key_type.dart';

/// Formatador de máscara em tempo real para todos os tipos de chave Pix:
/// - CPF: `000.000.000-00`
/// - CNPJ: `00.000.000/0000-00`
/// - Telefone: `(00) 0000-0000` ou `(00) 00000-0000`
/// - E-mail: remove espaços, limita a 77 caracteres
/// - Chave aleatória (EVP): 32 caracteres hexadecimais formatados em UUID (`8-4-4-4-12`)
class PixKeyInputFormatter extends TextInputFormatter {
  const PixKeyInputFormatter(this.keyType);

  final PixKeyType keyType;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String formatted = format(keyType, newValue.text);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  static String format(PixKeyType type, String raw) {
    switch (type) {
      case PixKeyType.cpf:
        return _formatCpf(raw);
      case PixKeyType.cnpj:
        return _formatCnpj(raw);
      case PixKeyType.phone:
        return _formatPhone(raw);
      case PixKeyType.email:
        return _formatEmail(raw);
      case PixKeyType.random:
        return _formatRandomKey(raw);
    }
  }

  static String _formatCpf(String raw) {
    String digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 11) {
      digits = digits.substring(0, 11);
    }
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i == 3 || i == 6) buffer.write('.');
      if (i == 9) buffer.write('-');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  static String _formatCnpj(String raw) {
    String digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 14) {
      digits = digits.substring(0, 14);
    }
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i == 2 || i == 5) buffer.write('.');
      if (i == 8) buffer.write('/');
      if (i == 12) buffer.write('-');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  static String _formatPhone(String raw) {
    String digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    // Se o usuário colou no formato E.164 (+5511999998888), remove o DDI 55 para mascarar.
    if (digits.startsWith('55') && (digits.length == 12 || digits.length == 13)) {
      digits = digits.substring(2);
    }
    if (digits.length > 11) {
      digits = digits.substring(0, 11);
    }
    if (digits.isEmpty) return '';

    final StringBuffer buffer = StringBuffer();
    final bool isElevenDigits = digits.length > 10;

    for (int i = 0; i < digits.length; i++) {
      if (i == 0) buffer.write('(');
      if (i == 2) buffer.write(') ');
      if (isElevenDigits && i == 7) buffer.write('-');
      if (!isElevenDigits && i == 6) buffer.write('-');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  static String _formatEmail(String raw) {
    String cleaned = raw.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.length > 77) {
      cleaned = cleaned.substring(0, 77);
    }
    return cleaned;
  }

  static String _formatRandomKey(String raw) {
    String hex = raw.replaceAll(RegExp(r'[^0-9a-fA-F]'), '').toLowerCase();
    if (hex.length > 32) {
      hex = hex.substring(0, 32);
    }
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < hex.length; i++) {
      if (i == 8 || i == 12 || i == 16 || i == 20) {
        buffer.write('-');
      }
      buffer.write(hex[i]);
    }
    return buffer.toString();
  }
}
