import 'package:flutter/material.dart';

/// Mixin obrigatório para nomear telas no sistema de rotas centralizado.
mixin RouteName on Widget {
  String get rota;
}

/// Navegação centralizada do Pix Fácil.
class Rota {
  Rota._();

  static final RouteObserver<PageRoute<dynamic>> routeObserver =
      RouteObserver<PageRoute<dynamic>>();

  static Future<T?> push<T>(BuildContext context, RouteName screen) {
    return Navigator.of(context).push<T>(
      MaterialPageRoute<T>(
        settings: RouteSettings(name: screen.rota),
        builder: (_) => screen,
      ),
    );
  }

  static Future<T?> pushReplacement<T, TO>(
    BuildContext context,
    RouteName screen, {
    TO? result,
  }) {
    return Navigator.of(context).pushReplacement<T, TO>(
      MaterialPageRoute<T>(
        settings: RouteSettings(name: screen.rota),
        builder: (_) => screen,
      ),
      result: result,
    );
  }

  static Future<T?> pushAndRemoveUntil<T>(
    BuildContext context,
    RouteName screen,
  ) {
    return Navigator.of(context).pushAndRemoveUntil<T>(
      MaterialPageRoute<T>(
        settings: RouteSettings(name: screen.rota),
        builder: (_) => screen,
      ),
      (_) => false,
    );
  }

  static void pop<T>(BuildContext context, [T? result]) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop<T>(result);
    }
  }
}
