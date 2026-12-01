import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pix_facil/core/navigation/rota.dart';
import 'package:pix_facil/core/style/app_colors.dart';
import 'package:pix_facil/core/style/app_sizes.dart';
import 'package:pix_facil/core/style/app_text_styles.dart';
import 'package:pix_facil/core/util/util.dart';
import 'package:pix_facil/data/model/transaction_model.dart';
import 'package:pix_facil/data/model/transaction_status.dart';
import 'package:pix_facil/ui/dialog/confirm_action_dialog.dart';
import 'package:pix_facil/ui/screen/new_charge/new_charge_screen.dart';
import 'package:pix_facil/ui/screen/pix_result/pix_result_view_model.dart';
import 'package:pix_facil/ui/widget/android_safe_area.dart';
import 'package:pix_facil/ui/widget/app_button.dart';
import 'package:pix_facil/ui/widget/app_card.dart';
import 'package:pix_facil/ui/widget/pix_qr_card.dart';
import 'package:pix_facil/ui/widget/status_badge.dart';

/// Tela de Resultado Pix: QR Code, Copia e Cola, compartilhamento e confirmação manual.
class PixResultScreen extends StatefulWidget with RouteName {
  const PixResultScreen({
    super.key,
    required this.transaction,
  });

  final TransactionModel transaction;

  @override
  String get rota => 'pix_result_screen';

  @override
  State<PixResultScreen> createState() => _PixResultScreenState();
}

class _PixResultScreenState extends State<PixResultScreen> {
  late final PixResultViewModel _viewModel;
  final GlobalKey _qrBoundaryKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _viewModel = PixResultViewModel(initialTransaction: widget.transaction);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _confirmMarkPaid() async {
    final bool confirmed = await ConfirmActionDialog.open(
      context,
      title: 'Marcar como paga manualmente?',
      message:
          'Confirme apenas depois de verificar no aplicativo do seu banco que '
          'o valor de ${Util.formatarCentavos(_viewModel.transaction.totalCents)} foi recebido.',
      confirmLabel: 'Confirmar pagamento',
    );
    if (!confirmed || !mounted) return;

    final bool ok = await _viewModel.markAsPaid();
    if (!mounted) return;
    if (ok) {
      Util.showSnackBar(context, 'Cobrança marcada como paga manualmente');
    } else if (_viewModel.errorMessage != null) {
      Util.showSnackBar(context, _viewModel.errorMessage!, isError: true);
    }
  }

  Future<void> _confirmCancel() async {
    final bool confirmed = await ConfirmActionDialog.open(
      context,
      title: 'Cancelar cobrança?',
      message:
          'A cobrança será marcada como cancelada no seu histórico local.',
      confirmLabel: 'Cancelar cobrança',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    final bool ok = await _viewModel.cancelCharge();
    if (!mounted) return;
    if (ok) {
      Util.showSnackBar(context, 'Cobrança cancelada');
    } else if (_viewModel.errorMessage != null) {
      Util.showSnackBar(context, _viewModel.errorMessage!, isError: true);
    }
  }

  Future<void> _shareQr() async {
    await _viewModel.shareQrCode(_qrBoundaryKey);
    if (!mounted) return;
    if (_viewModel.errorMessage != null) {
      Util.showSnackBar(context, _viewModel.errorMessage!, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cobrança Pix'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          tooltip: 'Voltar',
          onPressed: () => Rota.pop(context),
        ),
        actions: <Widget>[
          ListenableBuilder(
            listenable: _viewModel,
            builder: (BuildContext context, _) {
              return Padding(
                padding: const EdgeInsets.only(right: AppSizes.s16),
                child: Center(
                  child: StatusBadge(status: _viewModel.transaction.status),
                ),
              );
            },
          ),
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
                final TransactionModel tx = _viewModel.transaction;

                return ListView(
                  padding: const EdgeInsets.all(AppSizes.s16),
                  children: <Widget>[
                    PixQrCard(
                      transaction: tx,
                      repaintKey: _qrBoundaryKey,
                    ),
                    const SizedBox(height: AppSizes.s12),
                    // Aviso obrigatório: QR Code não confirma pagamento automaticamente
                    Container(
                      padding: const EdgeInsets.all(AppSizes.s12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.warningDarkBg
                            : AppColors.warningLightBg,
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusField),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Icon(
                            LucideIcons.triangleAlert,
                            size: 18,
                            color: isDark
                                ? AppColors.warningBright
                                : AppColors.warning,
                          ),
                          const SizedBox(width: AppSizes.s8),
                          Expanded(
                            child: Text(
                              'Gerar o QR Code não confirma o recebimento. '
                              'Verifique o extrato do seu banco antes de marcar como pago.',
                              style: AppTextStyles.caption(
                                color: isDark
                                    ? AppColors.warningBright
                                    : AppColors.warning,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.s16),
                    AppButton(
                      label: 'Copiar Pix Copia e Cola',
                      icon: LucideIcons.copy,
                      onPressed: () => Util.copiarParaAreaDeTransferencia(
                        context,
                        tx.payload,
                        mensagem: 'Código Pix Copia e Cola copiado!',
                      ),
                    ),
                    const SizedBox(height: AppSizes.s12),
                    AppButton(
                      label: 'Compartilhar QR Code',
                      icon: LucideIcons.share2,
                      variant: AppButtonVariant.secondary,
                      isLoading: _viewModel.isSharing,
                      onPressed: _shareQr,
                    ),
                    const SizedBox(height: AppSizes.s16),
                    AppCard(
                      padding: const EdgeInsets.all(AppSizes.s16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'PIX COPIA E COLA (BR CODE)',
                            style: AppTextStyles.overline(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSizes.s8),
                          SelectableText(
                            tx.payload,
                            style: AppTextStyles.mono(
                              color: scheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (tx.status == TransactionStatus.pending) ...<Widget>[
                      const SizedBox(height: AppSizes.s16),
                      AppButton(
                        label: 'Marcar como pago manualmente',
                        icon: LucideIcons.circleCheck,
                        variant: AppButtonVariant.outlined,
                        isLoading: _viewModel.isUpdatingStatus,
                        onPressed: _confirmMarkPaid,
                      ),
                      const SizedBox(height: AppSizes.s12),
                      AppButton(
                        label: 'Cancelar cobrança',
                        icon: LucideIcons.circleX,
                        variant: AppButtonVariant.destructive,
                        isLoading: _viewModel.isUpdatingStatus,
                        onPressed: _confirmCancel,
                      ),
                    ],
                    const SizedBox(height: AppSizes.s16),
                    AppButton(
                      label: 'Nova cobrança',
                      icon: LucideIcons.plus,
                      variant: AppButtonVariant.outlined,
                      onPressed: () => Rota.pushReplacement(
                        context,
                        const NewChargeScreen(),
                      ),
                    ),
                    const SizedBox(height: AppSizes.s16),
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
