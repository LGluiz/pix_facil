import 'dart:convert';

/// Calcula o CRC16-CCITT (polinômio 0x1021, valor inicial 0xFFFF) exigido
/// pelo padrão EMVCo / Banco Central do Brasil para o BR Code Pix.
class Crc16 {
  Crc16._();

  static const int _polynomial = 0x1021;
  static const int _initialValue = 0xFFFF;

  /// Retorna o CRC16 em 4 dígitos hexadecimais maiúsculos (ex: `1D3D`).
  static String calculate(String input) {
    final List<int> bytes = utf8.encode(input);
    int crc = _initialValue;

    for (final int byte in bytes) {
      crc ^= (byte << 8);
      for (int bit = 0; bit < 8; bit++) {
        if ((crc & 0x8000) != 0) {
          crc = ((crc << 1) ^ _polynomial) & 0xFFFF;
        } else {
          crc = (crc << 1) & 0xFFFF;
        }
      }
    }

    return crc.toRadixString(16).toUpperCase().padLeft(4, '0');
  }
}
