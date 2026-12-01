import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pix_facil/core/navigation/rota.dart';
import 'package:pix_facil/core/service/app_dependencies.dart';
import 'package:pix_facil/core/style/app_sizes.dart';
import 'package:pix_facil/core/style/app_text_styles.dart';
import 'package:pix_facil/ui/screen/pix_keys/pix_keys_screen.dart';
import 'package:pix_facil/ui/screen/products/products_screen.dart';
import 'package:pix_facil/ui/screen/settings/theme_view_model.dart';
import 'package:pix_facil/ui/widget/android_safe_area.dart';
import 'package:pix_facil/ui/widget/app_card.dart';

/// Tela de Configurações e Aparência (RF18, RF19, RF21).
class SettingsScreen extends StatelessWidget with RouteName {
  const SettingsScreen({super.key});

  @override
  String get rota => 'settings_screen';

  @override
  Widget build(BuildContext context) {
    final ThemeViewModel themeViewModel =
        AppDependencies.instance.themeViewModel;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações'),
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
            child: ListenableBuilder(
              listenable: themeViewModel,
              builder: (BuildContext context, _) {
                return ListView(
                  padding: const EdgeInsets.all(AppSizes.s16),
                  children: <Widget>[
                    Text(
                      'APARÊNCIA',
                      style: AppTextStyles.overline(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSizes.s8),
                    AppCard(
                      padding: const EdgeInsets.all(AppSizes.s16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Tema do aplicativo',
                            style: AppTextStyles.titleSmall(
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: AppSizes.s4),
                          Text(
                            'Escolha entre modo claro, escuro ou acompanhar o sistema.',
                            style: AppTextStyles.caption(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSizes.s16),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<ThemeMode>(
                              showSelectedIcon: false,
                              style: ButtonStyle(
                                padding: const WidgetStatePropertyAll<
                                    EdgeInsetsGeometry>(
                                  EdgeInsets.symmetric(
                                    horizontal: AppSizes.s8,
                                    vertical: AppSizes.s12,
                                  ),
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                              segments: const <ButtonSegment<ThemeMode>>[
                                ButtonSegment<ThemeMode>(
                                  value: ThemeMode.light,
                                  label: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      'Claro',
                                      maxLines: 1,
                                      softWrap: false,
                                    ),
                                  ),
                                  icon: Icon(LucideIcons.sun, size: 15),
                                ),
                                ButtonSegment<ThemeMode>(
                                  value: ThemeMode.dark,
                                  label: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      'Escuro',
                                      maxLines: 1,
                                      softWrap: false,
                                    ),
                                  ),
                                  icon: Icon(LucideIcons.moon, size: 15),
                                ),
                                ButtonSegment<ThemeMode>(
                                  value: ThemeMode.system,
                                  label: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      'Automático',
                                      maxLines: 1,
                                      softWrap: false,
                                    ),
                                  ),
                                  icon: Icon(LucideIcons.smartphone, size: 15),
                                ),
                              ],
                              selected: <ThemeMode>{themeViewModel.themeMode},
                              onSelectionChanged: (Set<ThemeMode> selection) {
                                if (selection.isNotEmpty) {
                                  themeViewModel.setThemeMode(selection.first);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.s24),
                    Text(
                      'CADASTROS',
                      style: AppTextStyles.overline(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSizes.s8),
                    AppCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: <Widget>[
                          ListTile(
                            leading: Icon(
                              LucideIcons.keyRound,
                              color: scheme.primary,
                            ),
                            title: Text(
                              'Chaves Pix',
                              style: AppTextStyles.titleSmall(
                                color: scheme.onSurface,
                              ),
                            ),
                            subtitle: Text(
                              'Gerenciar perfis de recebimento e chave padrão',
                              style: AppTextStyles.caption(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            trailing: const Icon(LucideIcons.chevronRight, size: 18),
                            onTap: () => Rota.push(
                              context,
                              const PixKeysScreen(),
                            ),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: Icon(
                              LucideIcons.package,
                              color: scheme.primary,
                            ),
                            title: Text(
                              'Produtos',
                              style: AppTextStyles.titleSmall(
                                color: scheme.onSurface,
                              ),
                            ),
                            subtitle: Text(
                              'Catálogo de itens e preços em centavos',
                              style: AppTextStyles.caption(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            trailing: const Icon(LucideIcons.chevronRight, size: 18),
                            onTap: () => Rota.push(
                              context,
                              const ProductsScreen(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.s24),
                    Text(
                      'SOBRE O PIX FÁCIL',
                      style: AppTextStyles.overline(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSizes.s8),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Icon(
                                LucideIcons.wifiOff,
                                size: 20,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: AppSizes.s12),
                              Expanded(
                                child: Text(
                                  '100% offline e privado',
                                  style: AppTextStyles.titleSmall(
                                    color: scheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSizes.s8),
                          Text(
                            'Todos os seus perfis Pix, produtos e histórico ficam '
                            'armazenados localmente no seu dispositivo em SQLite, '
                            'sem necessidade de conta ou conexão com internet.',
                            style: AppTextStyles.body(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSizes.s16),
                          const Divider(height: 1),
                          const SizedBox(height: AppSizes.s16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Icon(
                                LucideIcons.info,
                                size: 20,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: AppSizes.s12),
                              Expanded(
                                child: Text(
                                  'Aviso importante: o Pix Fácil não é uma instituição '
                                  'financeira, não intermedeia pagamentos e não realiza '
                                  'confirmação bancária automática. Sempre confira o '
                                  'recebimento no extrato do seu banco antes de marcar '
                                  'uma cobrança como paga.',
                                  style: AppTextStyles.caption(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSizes.s16),
                          Text(
                            'Pix Fácil • Versão 1.0.0 (MVP)',
                            style: AppTextStyles.caption(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
