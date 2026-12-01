import 'package:flutter/services.dart';
import 'package:pix_facil/core/util/util.dart';

/// Formatador de entrada monetária em centavos (`R$ 0,00`), sem uso de `double`.
class CurrencyInputFormatter extends TextInputFormatter {
  CurrencyInputFormatter({this.maxDigits = 10});

  final int maxDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String digits = Util.onlyDigits(newValue.text);
    if (digits.length > maxDigits) {
      digits = digits.substring(0, maxDigits);
    }

    final int cents = int.tryParse(digits) ?? 0;
    final String formatted = Util.formatarCentavos(cents);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
