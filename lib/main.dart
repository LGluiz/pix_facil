import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pix_facil/core/navigation/rota.dart';
import 'package:pix_facil/core/service/app_dependencies.dart';
import 'package:pix_facil/core/style/app_theme.dart';
import 'package:pix_facil/ui/screen/settings/theme_view_model.dart';
import 'package:pix_facil/ui/screen/splash/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LucideIcons.forceCompileTimeTreeShaking();
  runApp(const PixFacilApp());
}

class PixFacilApp extends StatelessWidget {
  const PixFacilApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeViewModel themeViewModel =
        AppDependencies.instance.themeViewModel;

    return ListenableBuilder(
      listenable: themeViewModel,
      builder: (BuildContext context, _) {
        return MaterialApp(
          title: 'Pix Fácil',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeViewModel.themeMode,
          navigatorObservers: <NavigatorObserver>[Rota.routeObserver],
          home: const SplashScreen(),
        );
      },
    );
  }
}
