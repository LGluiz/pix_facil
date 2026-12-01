import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pix_facil/core/style/app_colors.dart';
import 'package:pix_facil/core/style/app_theme.dart';
import 'package:pix_facil/ui/screen/settings/theme_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Design System & ThemeViewModel (RF18, RF19, RF21)', () {
    test('tema claro e escuro respeitam a paleta oficial Pix Fácil', () {
      final ThemeData light = AppTheme.light;
      final ThemeData dark = AppTheme.dark;

      expect(light.brightness, equals(Brightness.light));
      expect(light.scaffoldBackgroundColor, equals(AppColors.backgroundLight));
      expect(light.colorScheme.primary, equals(AppColors.primary));
      expect(light.colorScheme.surface, equals(AppColors.surfaceLight));

      expect(dark.brightness, equals(Brightness.dark));
      expect(dark.scaffoldBackgroundColor, equals(AppColors.backgroundDark));
      expect(dark.colorScheme.surface, equals(AppColors.surfaceDark));
    });

    test('persiste alternância entre Claro, Escuro e Automático', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final ThemeViewModel vm = ThemeViewModel();

      await vm.load();
      expect(vm.themeMode, equals(ThemeMode.system));

      await vm.setThemeMode(ThemeMode.dark);
      expect(vm.themeMode, equals(ThemeMode.dark));

      final ThemeViewModel reloaded = ThemeViewModel();
      await reloaded.load();
      expect(reloaded.themeMode, equals(ThemeMode.dark));

      await reloaded.setThemeMode(ThemeMode.light);
      expect(reloaded.themeMode, equals(ThemeMode.light));

      vm.dispose();
      reloaded.dispose();
    });
  });
}
