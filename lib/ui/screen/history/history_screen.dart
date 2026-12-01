import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pix_facil/core/navigation/rota.dart';
import 'package:pix_facil/core/style/app_sizes.dart';
import 'package:pix_facil/core/style/app_text_styles.dart';
import 'package:pix_facil/core/util/util.dart';
import 'package:pix_facil/data/model/transaction_model.dart';
import 'package:pix_facil/data/model/transaction_status.dart';
import 'package:pix_facil/ui/dialog/confirm_action_dialog.dart';
import 'package:pix_facil/ui/screen/charge_detail/charge_detail_screen.dart';
import 'package:pix_facil/ui/screen/history/history_view_model.dart';
import 'package:pix_facil/ui/widget/android_safe_area.dart';
import 'package:pix_facil/ui/widget/app_card.dart';
import 'package:pix_facil/ui/widget/empty_state_widget.dart';
import 'package:pix_facil/ui/widget/money_display.dart';
import 'package:pix_facil/ui/widget/status_badge.dart';

/// Tela de histórico de cobranças Pix com filtro por status (RF14–RF17).
class HistoryScreen extends StatefulWidget with RouteName {
  const HistoryScreen({
    super.key,
    this.embedded = false,
    this.refreshToken = 0,
    this.onDataChanged,
  });

  final bool embedded;
  final int refreshToken;
  final VoidCallback? onDataChanged;

  @override
  String get rota => 'history_screen';

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> with RouteAware {
  final HistoryViewModel _viewModel = HistoryViewModel();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _viewModel.load());
  }

  @override
  void didUpdateWidget(covariant HistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) {
      _viewModel.load();
    }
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
    _viewModel.load();
  }

  @override
  void dispose() {
    Rota.routeObserver.unsubscribe(this);
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openDetails(TransactionModel tx) async {
    await Rota.push(context, ChargeDetailScreen(transactionId: tx.id));
    if (!mounted) return;
    await _viewModel.load();
    widget.onDataChanged?.call();
  }

  Future<void> _deleteCancelled(TransactionModel tx) async {
    final bool confirmed = await ConfirmActionDialog.open(
      context,
      title: 'Excluir cobrança cancelada?',
      message:
          'Esta cobrança de ${Util.formatarCentavos(tx.totalCents)} será removida permanentemente do histórico.',
      confirmLabel: 'Excluir',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    final bool ok = await _viewModel.deleteCancelled(tx.id);
    if (!mounted) return;
    if (ok) {
      widget.onDataChanged?.call();
      Util.showSnackBar(context, 'Cobrança excluída');
    } else if (_viewModel.errorMessage != null) {
      Util.showSnackBar(context, _viewModel.errorMessage!, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.embedded,
        leading: widget.embedded
            ? null
            : IconButton(
                icon: const Icon(LucideIcons.arrowLeft),
                tooltip: 'Voltar',
                onPressed: () => Rota.pop(context),
              ),
        title: const Text('Histórico'),
        actions: <Widget>[
          IconButton(
            onPressed: _viewModel.load,
            tooltip: 'Atualizar',
            icon: const Icon(LucideIcons.refreshCw, size: 20),
          ),
          const SizedBox(width: AppSizes.s4),
        ],
      ),
      body: AndroidSafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: ListenableBuilder(
              listenable: _viewModel,
              builder: (BuildContext context, _) {
                return Column(
                  children: <Widget>[
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.s16,
                        vertical: AppSizes.s8,
                      ),
                      child: Row(
                        children: <Widget>[
                          ChoiceChip(
                            label: const Text('Todas'),
                            selected: _viewModel.statusFilter == null,
                            onSelected: (_) => _viewModel.setStatusFilter(null),
                          ),
                          const SizedBox(width: AppSizes.s8),
                          ChoiceChip(
                            label: const Text('Pendentes'),
                            selected: _viewModel.statusFilter ==
                                TransactionStatus.pending,
                            onSelected: (_) => _viewModel
                                .setStatusFilter(TransactionStatus.pending),
                          ),
                          const SizedBox(width: AppSizes.s8),
                          ChoiceChip(
                            label: const Text('Pagas'),
                            selected: _viewModel.statusFilter ==
                                TransactionStatus.paid,
                            onSelected: (_) => _viewModel
                                .setStatusFilter(TransactionStatus.paid),
                          ),
                          const SizedBox(width: AppSizes.s8),
                          ChoiceChip(
                            label: const Text('Canceladas'),
                            selected: _viewModel.statusFilter ==
                                TransactionStatus.cancelled,
                            onSelected: (_) => _viewModel
                                .setStatusFilter(TransactionStatus.cancelled),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _viewModel.isLoading &&
                              _viewModel.transactions.isEmpty
                          ? const Center(child: CircularProgressIndicator())
                          : _viewModel.transactions.isEmpty
                              ? EmptyStateWidget(
                                  icon: LucideIcons.receiptText,
                                  title: 'Nenhuma cobrança registrada',
                                  subtitle: _viewModel.statusFilter == null
                                      ? 'Todas as cobranças Pix que você gerar aparecerão aqui.'
                                      : 'Nenhuma cobrança com status "${_viewModel.statusFilter!.label}".',
                                )
                              : RefreshIndicator(
                                  onRefresh: _viewModel.load,
                                  child: ListView.separated(
                                    padding: const EdgeInsets.fromLTRB(
                                      AppSizes.s16,
                                      AppSizes.s8,
                                      AppSizes.s16,
                                      AppSizes.s24,
                                    ),
                                    itemCount: _viewModel.transactions.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: AppSizes.s12),
                                    itemBuilder:
                                        (BuildContext context, int index) {
                                      final TransactionModel tx =
                                          _viewModel.transactions[index];
                                      return AppCard(
                                        onTap: () => _openDetails(tx),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Row(
                                              children: <Widget>[
                                                Expanded(
                                                  child: MoneyDisplay(
                                                    cents: tx.totalCents,
                                                    size:
                                                        MoneyDisplaySize.medium,
                                                  ),
                                                ),
                                                StatusBadge(status: tx.status),
                                                if (tx.status ==
                                                    TransactionStatus
                                                        .cancelled) ...<Widget>[
                                                  const SizedBox(
                                                    width: AppSizes.s4,
                                                  ),
                                                  IconButton(
                                                    onPressed: () =>
                                                        _deleteCancelled(tx),
                                                    tooltip: 'Excluir cobrança',
                                                    visualDensity:
                                                        VisualDensity.compact,
                                                    icon: Icon(
                                                      LucideIcons.trash2,
                                                      size: 18,
                                                      color: scheme.error,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                            const SizedBox(height: AppSizes.s8),
                                            Row(
                                              children: <Widget>[
                                                Icon(
                                                  LucideIcons.keyRound,
                                                  size: 14,
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                ),
                                                const SizedBox(
                                                  width: AppSizes.s4 + 2,
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    '${tx.receiverLabel} (${tx.receiverMerchantName})',
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: AppTextStyles
                                                        .bodyMedium(
                                                      color: scheme
                                                          .onSurfaceVariant,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: AppSizes.s4),
                                            Row(
                                              children: <Widget>[
                                                Text(
                                                  Util.formatarDataHora(
                                                    tx.createdAt,
                                                  ),
                                                  style: AppTextStyles.caption(
                                                    color:
                                                        scheme.onSurfaceVariant,
                                                  ),
                                                ),
                                                const Spacer(),
                                                Text(
                                                  tx.items.isEmpty
                                                      ? 'Valor manual'
                                                      : '${tx.items.length} ${tx.items.length == 1 ? 'item' : 'itens'}',
                                                  style: AppTextStyles.caption(
                                                    color: scheme.primary,
                                                  ).copyWith(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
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
