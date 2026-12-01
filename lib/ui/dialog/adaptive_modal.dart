import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pix_facil/core/navigation/rota.dart';
import 'package:pix_facil/core/style/app_sizes.dart';
import 'package:pix_facil/core/style/app_text_styles.dart';
import 'package:pix_facil/core/util/util.dart';
import 'package:pix_facil/ui/widget/android_safe_area.dart';

/// Abre conteúdo interativo como BottomSheet no celular (`< 600dp`) e como
/// nova Screen completa com `Scaffold`, `AppBar` e `maxWidth: 768` em telas largas (`>= 600dp`).
Future<T?> showAdaptiveModal<T>({
  required BuildContext context,
  required String title,
  required String routeName,
  required WidgetBuilder builder,
}) {
  if (Util.isLargeScreen(context)) {
    return Rota.push<T>(
      context,
      _AdaptiveModalScreen(
        title: title,
        routeName: routeName,
        contentBuilder: builder,
      ),
    );
  }

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: Util.isAndroid,
    builder: (BuildContext sheetContext) {
      final double bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      final ColorScheme scheme = Theme.of(sheetContext).colorScheme;

      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.s20,
            AppSizes.s12,
            AppSizes.s20,
            AppSizes.s24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.outline,
                    borderRadius: BorderRadius.circular(AppSizes.radiusPill),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.s16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      title,
                      style: AppTextStyles.titleMedium(color: scheme.onSurface),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Rota.pop(sheetContext),
                    tooltip: 'Fechar',
                    icon: const Icon(LucideIcons.x, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.s12),
              builder(sheetContext),
            ],
          ),
        ),
      );
    },
  );
}

class _AdaptiveModalScreen extends StatelessWidget with RouteName {
  const _AdaptiveModalScreen({
    required this.title,
    required this.routeName,
    required this.contentBuilder,
  });

  final String title;
  final String routeName;
  final WidgetBuilder contentBuilder;

  @override
  String get rota => routeName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          tooltip: 'Voltar',
          onPressed: () => Rota.pop(context),
        ),
      ),
      body: AndroidSafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.s24),
              child: contentBuilder(context),
            ),
          ),
        ),
      ),
    );
  }
}
