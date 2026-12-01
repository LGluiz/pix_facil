import 'package:flutter/material.dart';
import 'package:pix_facil/core/util/local_storage.dart';

/// ViewModel global responsável pelo tema do aplicativo (Claro, Escuro e Automático).
class ThemeViewModel extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  Future<void> load() async {
    _themeMode = await LocalStorage.getThemeMode();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await LocalStorage.saveThemeMode(mode);
  }

  /// Alternância rápida claro/escuro considerando o brilho efetivo atual.
  Future<void> toggleLightDark(Brightness currentBrightness) async {
    final ThemeMode next =
        currentBrightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }
}
