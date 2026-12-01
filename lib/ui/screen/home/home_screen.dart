import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pix_facil/core/navigation/rota.dart';
import 'package:pix_facil/core/pix/pix_key_validator.dart';
import 'package:pix_facil/core/style/app_colors.dart';
import 'package:pix_facil/core/style/app_sizes.dart';
import 'package:pix_facil/core/style/app_text_styles.dart';
import 'package:pix_facil/core/util/util.dart';
import 'package:pix_facil/data/model/pix_profile_model.dart';
import 'package:pix_facil/data/model/transaction_model.dart';
import 'package:pix_facil/data/repository/transaction_repository.dart';
import 'package:pix_facil/ui/screen/charge_detail/charge_detail_screen.dart';
import 'package:pix_facil/ui/screen/history/history_screen.dart';
import 'package:pix_facil/ui/screen/home/home_view_model.dart';
import 'package:pix_facil/ui/screen/new_charge/new_charge_screen.dart';
import 'package:pix_facil/ui/screen/pix_keys/pix_keys_screen.dart';
import 'package:pix_facil/ui/screen/products/products_screen.dart';
import 'package:pix_facil/ui/screen/settings/settings_screen.dart';
import 'package:pix_facil/ui/widget/android_safe_area.dart';
import 'package:pix_facil/ui/widget/app_button.dart';
import 'package:pix_facil/ui/widget/app_card.dart';
import 'package:pix_facil/ui/widget/empty_state_widget.dart';
import 'package:pix_facil/ui/widget/money_display.dart';
import 'package:pix_facil/ui/widget/status_badge.dart';

/// Tela principal (Home) com navegação responsiva para celular e tablet/web.
class HomeScreen extends StatefulWidget with RouteName {
  const HomeScreen({super.key});

  @override
  String get rota => 'home_screen';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  final HomeViewModel _viewModel = HomeViewModel();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.loadDashboard();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ModalRoute<dynamic>? route = ModalRoute.of(context);
    if (route is PageRoute<dynamic>) {
      Rota.routeObserver.subscribe(this, route);
    }
  }

  @override
  void didPopNext() {
    _viewModel.loadDashboard(notifyTabs: true);
  }

  @override
  void dispose() {
    Rota.routeObserver.unsubscribe(this);
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openNewCharge() async {
    await Rota.push(context, const NewChargeScreen());
    if (mounted) {
      await _viewModel.loadDashboard(notifyTabs: true);
    }
  }

  Future<void> _openSettings() async {
    await Rota.push(context, const SettingsScreen());
    if (mounted) {
      await _viewModel.loadDashboard(notifyTabs: true);
    }
  }

  Future<void> _openDetail(TransactionModel tx) async {
    await Rota.push(context, ChargeDetailScreen(transactionId: tx.id));
    if (mounted) {
      await _viewModel.loadDashboard(notifyTabs: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isLarge = Util.isLargeScreen(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (BuildContext context, _) {
        final Widget body = IndexedStack(
          index: _viewModel.selectedTab,
          children: <Widget>[
            _DashboardTab(
              viewModel: _viewModel,
              onNewCharge: _openNewCharge,
              onOpenSettings: _openSettings,
              onOpenDetail: _openDetail,
              onSelectTab: _viewModel.selectTab,
            ),
            ProductsScreen(
              embedded: true,
              refreshToken: _viewModel.refreshToken,
            ),
            PixKeysScreen(
              embedded: true,
              refreshToken: _viewModel.refreshToken,
              onDataChanged: _viewModel.loadDashboard,
            ),
            HistoryScreen(
              embedded: true,
              refreshToken: _viewModel.refreshToken,
              onDataChanged: _viewModel.loadDashboard,
            ),
          ],
        );

        if (isLarge) {
          return Scaffold(
            body: Row(
              children: <Widget>[
                NavigationRail(
                  selectedIndex: _viewModel.selectedTab,
                  onDestinationSelected: _viewModel.selectTab,
                  extended: MediaQuery.sizeOf(context).width >= 960,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSizes.s16),
                    child: FloatingActionButton(
                      heroTag: 'rail_new_charge_fab',
                      elevation: 0,
                      backgroundColor: scheme.primary,
                      foregroundColor: scheme.onPrimary,
                      tooltip: 'Nova cobrança',
                      onPressed: _openNewCharge,
                      child: const Icon(LucideIcons.qrCode),
                    ),
                  ),
                  trailing: Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: AppSizes.s16),
                        child: IconButton(
                          tooltip: 'Configurações',
                          onPressed: _openSettings,
                          icon: const Icon(LucideIcons.settings),
                        ),
                      ),
                    ),
                  ),
                  destinations: const <NavigationRailDestination>[
                    NavigationRailDestination(
                      icon: Icon(LucideIcons.house),
                      label: Text('Início'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(LucideIcons.package),
                      label: Text('Produtos'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(LucideIcons.keyRound),
                      label: Text('Chaves Pix'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(LucideIcons.receiptText),
                      label: Text('Histórico'),
                    ),
                  ],
                ),
                VerticalDivider(width: 1, color: scheme.outline),
                Expanded(child: body),
              ],
            ),
          );
        }

        return Scaffold(
          body: body,
          bottomNavigationBar: _SlimBottomNavBar(
            selectedIndex: _viewModel.selectedTab,
            onDestinationSelected: _viewModel.selectTab,
          ),
        );
      },
    );
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab({
    required this.viewModel,
    required this.onNewCharge,
    required this.onOpenSettings,
    required this.onOpenDetail,
    required this.onSelectTab,
  });

  final HomeViewModel viewModel;
  final VoidCallback onNewCharge;
  final VoidCallback onOpenSettings;
  final ValueChanged<TransactionModel> onOpenDetail;
  final ValueChanged<int> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final TransactionSummary summary = viewModel.summary;
    final PixProfileModel? defaultProfile = viewModel.defaultProfile;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSizes.s16,
        title: Row(
          children: <Widget>[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                LucideIcons.qrCode,
                size: 18,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: AppSizes.s12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Pix Fácil',
                  style: AppTextStyles.titleMedium(color: scheme.onSurface),
                ),
                Text(
                  'Cobrar nunca foi tão simples.',
                  style: AppTextStyles.caption(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Configurações',
            onPressed: onOpenSettings,
            icon: const Icon(LucideIcons.settings, size: 20),
          ),
          const SizedBox(width: AppSizes.s4),
        ],
      ),
      body: AndroidSafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxDashboardWidth,
            ),
            child: RefreshIndicator(
              onRefresh: viewModel.loadDashboard,
              child: ListView(
                padding: const EdgeInsets.all(AppSizes.s16),
                children: <Widget>[
                  // Card Hero com CTA principal Nova Cobrança
                  Container(
                    padding: const EdgeInsets.all(AppSizes.s20),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surfaceDark : AppColors.secondary,
                      borderRadius: BorderRadius.circular(AppSizes.radiusCard),
                      border: isDark
                          ? Border.all(color: AppColors.borderDark)
                          : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'CONFIRMADO HOJE (MANUAL)',
                                    style: AppTextStyles.overline(
                                      color: AppColors.accent,
                                    ),
                                  ),
                                  const SizedBox(height: AppSizes.s4),
                                  MoneyDisplay(
                                    cents: summary.todayPaidCents,
                                    size: MoneyDisplaySize.large,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSizes.s12,
                                vertical: AppSizes.s8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                                borderRadius:
                                    BorderRadius.circular(AppSizes.radiusField),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: <Widget>[
                                  Text(
                                    '${summary.pendingCount} pendentes',
                                    style: AppTextStyles.caption(
                                      color: AppColors.accent,
                                    ).copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    Util.formatarCentavos(summary.pendingCents),
                                    style: AppTextStyles.caption(
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (defaultProfile != null) ...<Widget>[
                          const SizedBox(height: AppSizes.s12),
                          Text(
                            'Chave padrão: ${defaultProfile.label} • '
                            '${PixKeyValidator.formatForDisplay(defaultProfile.keyType, defaultProfile.pixKey)}',
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption(
                              color: Colors.white.withValues(alpha: 0.78),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSizes.s20),
                        AppButton(
                          label: 'GERAR PIX — NOVA COBRANÇA',
                          icon: LucideIcons.qrCode,
                          onPressed: onNewCharge,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.s16),
                  // Resumo em 2 cards
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: AppCard(
                          onTap: () => onSelectTab(3),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Icon(
                                    LucideIcons.circleCheck,
                                    size: 16,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: AppSizes.s8),
                                  Text(
                                    'Pagas (${summary.paidCount})',
                                    style: AppTextStyles.caption(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSizes.s8),
                              MoneyDisplay(
                                cents: summary.paidCents,
                                size: MoneyDisplaySize.medium,
                                color: scheme.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.s12),
                      Expanded(
                        child: AppCard(
                          onTap: () => onSelectTab(3),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Icon(
                                    LucideIcons.clock,
                                    size: 16,
                                    color: isDark
                                        ? AppColors.warningBright
                                        : AppColors.warning,
                                  ),
                                  const SizedBox(width: AppSizes.s8),
                                  Text(
                                    'Pendentes (${summary.pendingCount})',
                                    style: AppTextStyles.caption(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSizes.s8),
                              MoneyDisplay(
                                cents: summary.pendingCents,
                                size: MoneyDisplaySize.medium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.s20),
                  // Atalhos rápidos
                  Text(
                    'ATALHOS RÁPIDOS',
                    style: AppTextStyles.overline(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSizes.s8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _ShortcutTile(
                          icon: LucideIcons.package,
                          label: 'Produtos',
                          onTap: () => onSelectTab(1),
                        ),
                      ),
                      const SizedBox(width: AppSizes.s8),
                      Expanded(
                        child: _ShortcutTile(
                          icon: LucideIcons.keyRound,
                          label: 'Chaves Pix',
                          onTap: () => onSelectTab(2),
                        ),
                      ),
                      const SizedBox(width: AppSizes.s8),
                      Expanded(
                        child: _ShortcutTile(
                          icon: LucideIcons.receiptText,
                          label: 'Histórico',
                          onTap: () => onSelectTab(3),
                        ),
                      ),
                      const SizedBox(width: AppSizes.s8),
                      Expanded(
                        child: _ShortcutTile(
                          icon: LucideIcons.settings,
                          label: 'Ajustes',
                          onTap: onOpenSettings,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.s24),
                  // Cobranças recentes
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'COBRANÇAS RECENTES',
                        style: AppTextStyles.overline(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      if (viewModel.recentTransactions.isNotEmpty)
                        TextButton(
                          onPressed: () => onSelectTab(3),
                          child: const Text('Ver todas'),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.s8),
                  if (viewModel.recentTransactions.isEmpty)
                    AppCard(
                      child: EmptyStateWidget(
                        icon: LucideIcons.qrCode,
                        title: 'Pronto para sua primeira cobrança',
                        subtitle:
                            'Toque em "Nova cobrança" para digitar um valor ou escolher produtos e gerar seu QR Code Pix instantaneamente.',
                        actionLabel: 'Nova cobrança',
                        onAction: onNewCharge,
                      ),
                    )
                  else
                    ...viewModel.recentTransactions.map((TransactionModel tx) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSizes.s8),
                        child: AppCard(
                          onTap: () => onOpenDetail(tx),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    MoneyDisplay(
                                      cents: tx.totalCents,
                                      size: MoneyDisplaySize.medium,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${tx.receiverLabel} • ${Util.formatarDataHora(tx.createdAt)}',
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.caption(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSizes.s8),
                              StatusBadge(status: tx.status),
                            ],
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: AppSizes.s16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.s8,
        vertical: AppSizes.s12,
      ),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 20, color: scheme.primary),
          const SizedBox(height: AppSizes.s8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption(color: scheme.onSurface),
          ),
        ],
      ),
    );
  }
}

class _SlimBottomNavBar extends StatelessWidget {
  const _SlimBottomNavBar({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const List<(IconData, String)> _items = <(IconData, String)>[
    (LucideIcons.house, 'Início'),
    (LucideIcons.package, 'Produtos'),
    (LucideIcons.keyRound, 'Chaves'),
    (LucideIcons.receiptText, 'Histórico'),
  ];

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color indicatorColor =
        isDark ? AppColors.secondary : AppColors.accent.withValues(alpha: 0.55);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          top: BorderSide(color: scheme.outline, width: 1),
        ),
      ),
      child: AndroidSafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.s8,
            AppSizes.s4,
            AppSizes.s8,
            AppSizes.s8,
          ),
          child: Row(
            children: _items.asMap().entries.map((
              MapEntry<int, (IconData, String)> entry,
            ) {
              final int index = entry.key;
              final (IconData icon, String label) = entry.value;
              final bool selected = index == selectedIndex;
              final Color itemColor =
                  selected ? scheme.primary : scheme.onSurfaceVariant;

              return Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppSizes.radiusField),
                    onTap: () => onDestinationSelected(index),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSizes.s4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.s16,
                              vertical: AppSizes.s4,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? indicatorColor
                                  : Colors.transparent,
                              borderRadius:
                                  BorderRadius.circular(AppSizes.radiusPill),
                            ),
                            child: Icon(icon, size: 20, color: itemColor),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption(color: itemColor)
                                .copyWith(
                              fontSize: 11,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
