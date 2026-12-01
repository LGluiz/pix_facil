import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pix_facil/core/navigation/rota.dart';
import 'package:pix_facil/core/pix/pix_key_validator.dart';
import 'package:pix_facil/core/style/app_sizes.dart';
import 'package:pix_facil/core/style/app_text_styles.dart';
import 'package:pix_facil/core/util/util.dart';
import 'package:pix_facil/data/model/transaction_item_model.dart';
import 'package:pix_facil/data/model/transaction_model.dart';
import 'package:pix_facil/data/model/transaction_status.dart';
import 'package:pix_facil/ui/dialog/confirm_action_dialog.dart';
import 'package:pix_facil/ui/screen/charge_detail/charge_detail_view_model.dart';
import 'package:pix_facil/ui/screen/pix_result/pix_result_screen.dart';
import 'package:pix_facil/ui/widget/android_safe_area.dart';
import 'package:pix_facil/ui/widget/app_button.dart';
import 'package:pix_facil/ui/widget/app_card.dart';
import 'package:pix_facil/ui/widget/empty_state_widget.dart';
import 'package:pix_facil/ui/widget/money_display.dart';
import 'package:pix_facil/ui/widget/status_badge.dart';

/// Tela de detalhes completos de uma cobrança registrada no histórico (RF17–RF20).
class ChargeDetailScreen extends StatefulWidget with RouteName {
  const ChargeDetailScreen({
    super.key,
    required this.transactionId,
  });

  final String transactionId;

  @override
  String get rota => 'charge_detail_screen';

  @override
  State<ChargeDetailScreen> createState() => _ChargeDetailScreenState();
}

class _ChargeDetailScreenState extends State<ChargeDetailScreen> {
  late final ChargeDetailViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ChargeDetailViewModel(transactionId: widget.transactionId);
    WidgetsBinding.instance.addPostFrameCallback((_) => _viewModel.load());
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _markAsPaid(TransactionModel tx) async {
    final bool confirmed = await ConfirmActionDialog.open(
      context,
      title: 'Marcar como paga manualmente?',
      message:
          'Confirme apenas após validar no seu banco que ${Util.formatarCentavos(tx.totalCents)} entrou na conta.',
      confirmLabel: 'Confirmar pagamento',
    );
    if (!confirmed || !mounted) return;

    final bool ok = await _viewModel.markAsPaid();
    if (!mounted) return;
    if (ok) {
      Util.showSnackBar(context, 'Cobrança marcada como paga manualmente');
    }
  }

  Future<void> _cancelCharge() async {
    final bool confirmed = await ConfirmActionDialog.open(
      context,
      title: 'Cancelar cobrança?',
      message: 'Esta cobrança será marcada como cancelada no histórico.',
      confirmLabel: 'Cancelar cobrança',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    final bool ok = await _viewModel.cancelCharge();
    if (!mounted) return;
    if (ok) {
      Util.showSnackBar(context, 'Cobrança cancelada');
    }
  }

  Future<void> _reopenCharge() async {
    final bool ok = await _viewModel.markAsPending();
    if (!mounted) return;
    if (ok) {
      Util.showSnackBar(context, 'Cobrança reaberta como pendente');
    }
  }

  Future<void> _deleteCharge() async {
    final bool confirmed = await ConfirmActionDialog.open(
      context,
      title: 'Excluir cobrança cancelada?',
      message:
          'Esta cobrança será removida permanentemente do histórico deste aparelho.',
      confirmLabel: 'Excluir',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    final bool ok = await _viewModel.deleteCancelled();
    if (!mounted) return;
    if (ok) {
      Util.showSnackBar(context, 'Cobrança excluída');
      Rota.pop(context);
    } else if (_viewModel.errorMessage != null) {
      Util.showSnackBar(context, _viewModel.errorMessage!, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes da cobrança'),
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
              listenable: _viewModel,
              builder: (BuildContext context, _) {
                if (_viewModel.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                final TransactionModel? tx = _viewModel.transaction;
                if (tx == null) {
                  return EmptyStateWidget(
                    icon: LucideIcons.receiptText,
                    title: 'Cobrança não encontrada',
                    subtitle: _viewModel.errorMessage ??
                        'Não foi possível localizar os dados desta cobrança.',
                  );
                }

                return ListView(
                  padding: const EdgeInsets.all(AppSizes.s16),
                  children: <Widget>[
                    // Resumo principal
                    AppCard(
                      padding: const EdgeInsets.all(AppSizes.s20),
                      child: Column(
                        children: <Widget>[
                          StatusBadge(status: tx.status),
                          const SizedBox(height: AppSizes.s12),
                          MoneyDisplay(
                            cents: tx.totalCents,
                            size: MoneyDisplaySize.hero,
                            color: scheme.primary,
                            label: 'VALOR TOTAL',
                            alignment: CrossAxisAlignment.center,
                          ),
                          const SizedBox(height: AppSizes.s16),
                          const Divider(height: 1),
                          const SizedBox(height: AppSizes.s12),
                          _DetailRow(
                            label: 'Gerada em',
                            value: Util.formatarDataHora(tx.createdAt),
                          ),
                          if (tx.paidAt != null) ...<Widget>[
                            const SizedBox(height: AppSizes.s8),
                            _DetailRow(
                              label: 'Marcada paga em',
                              value: Util.formatarDataHora(tx.paidAt),
                            ),
                          ],
                          if (tx.description != null &&
                              tx.description!.trim().isNotEmpty) ...<Widget>[
                            const SizedBox(height: AppSizes.s8),
                            _DetailRow(
                              label: 'Observação',
                              value: tx.description!,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.s16),
                    // Dados históricos do recebedor (snapshot)
                    Text(
                      'RECEBEDOR (REGISTRO HISTÓRICO)',
                      style: AppTextStyles.overline(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSizes.s8),
                    AppCard(
                      child: Column(
                        children: <Widget>[
                          _DetailRow(label: 'Perfil', value: tx.receiverLabel),
                          const SizedBox(height: AppSizes.s8),
                          _DetailRow(
                            label: 'Nome',
                            value: tx.receiverMerchantName,
                          ),
                          const SizedBox(height: AppSizes.s8),
                          _DetailRow(
                            label: 'Cidade',
                            value: tx.receiverMerchantCity,
                          ),
                          const SizedBox(height: AppSizes.s8),
                          _DetailRow(
                            label: 'Tipo',
                            value: tx.receiverKeyType.label,
                          ),
                          const SizedBox(height: AppSizes.s8),
                          _DetailRow(
                            label: 'Chave Pix',
                            value: PixKeyValidator.formatForDisplay(
                              tx.receiverKeyType,
                              tx.receiverPixKey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.s16),
                    // Itens históricos
                    Text(
                      'ITENS DA COBRANÇA',
                      style: AppTextStyles.overline(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSizes.s8),
                    AppCard(
                      child: tx.items.isEmpty
                          ? Row(
                              children: <Widget>[
                                Icon(
                                  LucideIcons.calculator,
                                  size: 18,
                                  color: scheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: AppSizes.s12),
                                Expanded(
                                  child: Text(
                                    'Cobrança avulsa (valor manual)',
                                    style: AppTextStyles.body(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                Text(
                                  Util.formatarCentavos(tx.totalCents),
                                  style: AppTextStyles.titleSmall(
                                    color: scheme.onSurface,
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              children: tx.items
                                  .asMap()
                                  .entries
                                  .map((MapEntry<int, TransactionItemModel> entry) {
                                final TransactionItemModel item = entry.value;
                                final bool isLast =
                                    entry.key == tx.items.length - 1;
                                return Column(
                                  children: <Widget>[
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Text(
                                                item.productName,
                                                style: AppTextStyles.titleSmall(
                                                  color: scheme.onSurface,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${item.quantity}x ${Util.formatarCentavos(item.unitPriceCents)}',
                                                style: AppTextStyles.caption(
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          Util.formatarCentavos(
                                            item.subtotalCents,
                                          ),
                                          style: AppTextStyles.titleSmall(
                                            color: scheme.onSurface,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (!isLast) ...<Widget>[
                                      const SizedBox(height: AppSizes.s12),
                                      const Divider(height: 1),
                                      const SizedBox(height: AppSizes.s12),
                                    ],
                                  ],
                                );
                              }).toList(),
                            ),
                    ),
                    const SizedBox(height: AppSizes.s16),
                    // Ações de QR Code e Status Manual
                    if (tx.status != TransactionStatus.cancelled) ...<Widget>[
                      AppButton(
                        label: 'Abrir QR Code e compartilhar',
                        icon: LucideIcons.qrCode,
                        onPressed: () async {
                          await Rota.push(
                            context,
                            PixResultScreen(transaction: tx),
                          );
                          if (mounted) await _viewModel.load();
                        },
                      ),
                      const SizedBox(height: AppSizes.s12),
                      AppButton(
                        label: 'Copiar Pix Copia e Cola',
                        icon: LucideIcons.copy,
                        variant: AppButtonVariant.outlined,
                        onPressed: () => Util.copiarParaAreaDeTransferencia(
                          context,
                          tx.payload,
                          mensagem: 'Código Pix Copia e Cola copiado!',
                        ),
                      ),
                      const SizedBox(height: AppSizes.s12),
                    ],
                    if (tx.status == TransactionStatus.pending) ...<Widget>[
                      AppButton(
                        label: 'Marcar como pago manualmente',
                        icon: LucideIcons.circleCheck,
                        variant: AppButtonVariant.secondary,
                        isLoading: _viewModel.isUpdating,
                        onPressed: () => _markAsPaid(tx),
                      ),
                      const SizedBox(height: AppSizes.s12),
                      AppButton(
                        label: 'Cancelar cobrança',
                        icon: LucideIcons.circleX,
                        variant: AppButtonVariant.destructive,
                        isLoading: _viewModel.isUpdating,
                        onPressed: _cancelCharge,
                      ),
                    ] else ...<Widget>[
                      AppButton(
                        label: 'Voltar para pendente',
                        icon: LucideIcons.rotateCcw,
                        variant: AppButtonVariant.outlined,
                        isLoading: _viewModel.isUpdating,
                        onPressed: _reopenCharge,
                      ),
                      if (tx.status == TransactionStatus.cancelled) ...<Widget>[
                        const SizedBox(height: AppSizes.s12),
                        AppButton(
                          label: 'Excluir cobrança',
                          icon: LucideIcons.trash2,
                          variant: AppButtonVariant.destructive,
                          isLoading: _viewModel.isUpdating,
                          onPressed: _deleteCharge,
                        ),
                      ],
                    ],
                    const SizedBox(height: AppSizes.s24),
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: AppTextStyles.caption(color: scheme.onSurfaceVariant),
          ),
        ),
        const SizedBox(width: AppSizes.s8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppTextStyles.bodyMedium(color: scheme.onSurface),
          ),
        ),
      ],
    );
  }
}
