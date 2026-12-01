import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pix_facil/core/style/app_colors.dart';
import 'package:pix_facil/core/style/app_sizes.dart';

/// Catálogo central de funções utilitárias globais do Pix Fácil.
class Util {
  Util._();

  /// Formata valor inteiro em centavos para moeda brasileira (`R$ 24,00`).
  /// Garante precisão exata sem aritmética de ponto flutuante.
  static String formatarCentavos(int? cents, {bool withSymbol = true}) {
    final int value = cents ?? 0;
    final bool isNegative = value < 0;
    final int absValue = value.abs();
    final int reais = absValue ~/ 100;
    final int centavos = absValue % 100;

    final String reaisStr = reais.toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < reaisStr.length; i++) {
      final int remaining = reaisStr.length - i;
      buffer.write(reaisStr[i]);
      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write('.');
      }
    }

    final String centavosStr = centavos.toString().padLeft(2, '0');
    final String sign = isNegative ? '-' : '';
    final String formatted = '$buffer,$centavosStr';
    return withSymbol ? '${sign}R\$ $formatted' : '$sign$formatted';
  }

  /// Converte texto monetário (ex: "24,50", "R$ 1.250,00") para centavos inteiros.
  static int parseCentavos(String? texto) {
    if (texto == null) return 0;
    final String digits = onlyDigits(texto);
    if (digits.isEmpty) return 0;
    return int.tryParse(digits) ?? 0;
  }

  /// Converte centavos inteiros para string decimal no padrão Pix/EMV (`24.00`).
  static String centavosParaDecimalPix(int cents) {
    final int absValue = cents.abs();
    final int reais = absValue ~/ 100;
    final int centavos = absValue % 100;
    return '$reais.${centavos.toString().padLeft(2, '0')}';
  }

  /// Remove tudo que não for dígito numérico.
  static String onlyDigits(String? valor) {
    if (valor == null) return '';
    return valor.replaceAll(RegExp(r'[^0-9]'), '');
  }

  /// Retorna texto aparado ou null se vazio.
  static String? textoOuNulo(String? texto) {
    if (texto == null) return null;
    final String trimmed = texto.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Retorna texto aparado ou "—" se vazio.
  static String textoOuTraco(String? texto) {
    return textoOuNulo(texto) ?? '—';
  }

  /// Formata data e hora no padrão `dd/MM/yyyy às HH:mm`.
  static String formatarDataHora(DateTime? data) {
    if (data == null) return '—';
    final DateTime local = data.toLocal();
    final String dd = local.day.toString().padLeft(2, '0');
    final String mm = local.month.toString().padLeft(2, '0');
    final String yyyy = local.year.toString().padLeft(4, '0');
    final String hh = local.hour.toString().padLeft(2, '0');
    final String min = local.minute.toString().padLeft(2, '0');
    return '$dd/$mm/$yyyy às $hh:$min';
  }

  /// Formata data curta no padrão `dd/MM/yyyy`.
  static String formatarDataCurta(DateTime? data) {
    if (data == null) return '—';
    final DateTime local = data.toLocal();
    final String dd = local.day.toString().padLeft(2, '0');
    final String mm = local.month.toString().padLeft(2, '0');
    final String yyyy = local.year.toString().padLeft(4, '0');
    return '$dd/$mm/$yyyy';
  }

  /// Formata horário no padrão `HH:mm`.
  static String formatarHorario(DateTime? data) {
    if (data == null) return '—';
    final DateTime local = data.toLocal();
    final String hh = local.hour.toString().padLeft(2, '0');
    final String min = local.minute.toString().padLeft(2, '0');
    return '$hh:$min';
  }

  /// Validador de campo obrigatório para formulários.
  static String? validarObrigatorio(String? valor, {String? mensagem}) {
    if (valor == null || valor.trim().isEmpty) {
      return mensagem ?? 'Campo obrigatório';
    }
    return null;
  }

  /// Copia texto para área de transferência e exibe SnackBar padrão.
  static Future<void> copiarParaAreaDeTransferencia(
    BuildContext context,
    String text, {
    String? mensagem,
  }) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      showSnackBar(
        context,
        mensagem ?? 'Copiado para a área de transferência',
      );
    }
  }

  /// SnackBar padrão do Pix Fácil.
  static void showSnackBar(
    BuildContext context,
    String message, {
    Color? color,
    bool isError = false,
    Duration duration = const Duration(seconds: 3),
  }) {
    final ScaffoldMessengerState? messenger =
        ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        ),
        backgroundColor: color ?? (isError ? AppColors.error : AppColors.secondary),
        duration: duration,
      ),
    );
  }

  /// Retorna `true` para telas largas (>= 600dp: tablets, web, desktop).
  static bool isLargeScreen(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= AppSizes.largeScreenBreakpoint;
  }

  /// Retorna `true` quando executando nativamente em Android.
  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
}
