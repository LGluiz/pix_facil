import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pix_facil/core/navigation/rota.dart';
import 'package:pix_facil/core/pix/pix_key_validator.dart';
import 'package:pix_facil/core/style/app_colors.dart';
import 'package:pix_facil/core/style/app_sizes.dart';
import 'package:pix_facil/core/style/app_text_styles.dart';
import 'package:pix_facil/core/util/util.dart';
import 'package:pix_facil/data/model/pix_profile_model.dart';
import 'package:pix_facil/data/model/product_model.dart';
import 'package:pix_facil/data/model/transaction_model.dart';
import 'package:pix_facil/ui/dialog/adaptive_modal.dart';
import 'package:pix_facil/ui/screen/new_charge/new_charge_view_model.dart';
import 'package:pix_facil/ui/screen/pix_keys/pix_keys_screen.dart';
import 'package:pix_facil/ui/screen/pix_result/pix_result_screen.dart';
import 'package:pix_facil/ui/screen/products/products_screen.dart';
import 'package:pix_facil/ui/widget/android_safe_area.dart';
import 'package:pix_facil/ui/widget/app_button.dart';
import 'package:pix_facil/ui/widget/app_card.dart';
import 'package:pix_facil/ui/widget/empty_state_widget.dart';
import 'package:pix_facil/ui/widget/money_display.dart';

/// Tela de Nova Cobrança: calculadora manual, seleção de produtos e escolha de chave Pix.
class NewChargeScreen extends StatefulWidget with RouteName {
  const NewChargeScreen({super.key});

  @override
  String get rota => 'new_charge_screen';

  @override
  State<NewChargeScreen> createState() => _NewChargeScreenState();
}

class _NewChargeScreenState extends State<NewChargeScreen> {
  final NewChargeViewModel _viewModel = NewChargeViewModel();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _viewModel.load());
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _selectProfile() async {
    if (_viewModel.profiles.isEmpty) {
      await Rota.push(context, const PixKeysScreen());
      if (mounted) await _viewModel.load();
      return;
    }

    final PixProfileModel? chosen = await showAdaptiveModal<PixProfileModel>(
      context: context,
      title: 'Selecionar chave Pix',
      routeName: 'select_pix_profile_screen',
      builder: (BuildContext modalContext) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: _viewModel.profiles.map((PixProfileModel profile) {
            final bool isSelected = _viewModel.selectedProfile == profile;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.s8),
              child: AppCard(
                borderColor: isSelected
                    ? Theme.of(modalContext).colorScheme.primary
                    : null,
                onTap: () => Rota.pop<PixProfileModel>(modalContext, profile),
                child: Row(
                  children: <Widget>[
                    Icon(
                      isSelected
                          ? LucideIcons.circleCheck
                          : LucideIcons.keyRound,
                      size: 20,
                      color: isSelected
                          ? Theme.of(modalContext).colorScheme.primary
                          : Theme.of(modalContext).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSizes.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            profile.label,
                            style: AppTextStyles.titleSmall(
                              color: Theme.of(modalContext).colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${profile.keyType.label} • ${PixKeyValidator.formatForDisplay(profile.keyType, profile.pixKey)}',
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption(
                              color: Theme.of(modalContext)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );

    if (chosen != null) {
      _viewModel.selectProfile(chosen);
    }
  }

  Future<void> _generatePix() async {
    final TransactionModel? created = await _viewModel.generateCharge();
    if (!mounted) return;

    if (created != null) {
      await Rota.pushReplacement(
        context,
        PixResultScreen(transaction: created),
      );
    } else if (_viewModel.errorMessage != null) {
      Util.showSnackBar(context, _viewModel.errorMessage!, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nova cobrança'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          tooltip: 'Voltar',
          onPressed: () => Rota.pop(context),
        ),
        actions: <Widget>[
          ListenableBuilder(
            listenable: _viewModel,
            builder: (BuildContext context, _) {
              if (_viewModel.totalCents == 0) return const SizedBox.shrink();
              return TextButton(
                onPressed: _viewModel.clearAll,
                child: const Text('Limpar'),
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
                if (_viewModel.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (_viewModel.profiles.isEmpty) {
                  return EmptyStateWidget(
                    icon: LucideIcons.keyRound,
                    title: 'Cadastre uma chave Pix primeiro',
                    subtitle:
                        'Para gerar cobranças Pix, você precisa de pelo menos um perfil recebedor cadastrado.',
                    actionLabel: 'Cadastrar chave Pix',
                    onAction: () async {
                      await Rota.push(context, const PixKeysScreen());
                      if (mounted) await _viewModel.load();
                    },
                  );
                }

                final PixProfileModel activeProfile =
                    _viewModel.selectedProfile!;

                return Column(
                  children: <Widget>[
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSizes.s16,
                          AppSizes.s8,
                          AppSizes.s16,
                          AppSizes.s16,
                        ),
                        children: <Widget>[
                          // Seletor de chave Pix
                          AppCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.s16,
                              vertical: AppSizes.s12,
                            ),
                            onTap: _selectProfile,
                            child: Row(
                              children: <Widget>[
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: scheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    LucideIcons.keyRound,
                                    size: 18,
                                    color: scheme.primary,
                                  ),
                                ),
                                const SizedBox(width: AppSizes.s12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        'RECEBER EM',
                                        style: AppTextStyles.overline(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${activeProfile.label} • ${PixKeyValidator.formatForDisplay(activeProfile.keyType, activeProfile.pixKey)}',
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.titleSmall(
                                          color: scheme.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  LucideIcons.chevronsUpDown,
                                  size: 18,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSizes.s12),
                          // Display destacado do total da cobrança
                          AppCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.s20,
                              vertical: AppSizes.s20,
                            ),
                            child: Column(
                              children: <Widget>[
                                MoneyDisplay(
                                  cents: _viewModel.totalCents,
                                  size: MoneyDisplaySize.hero,
                                  color: _viewModel.totalCents > 0
                                      ? scheme.primary
                                      : scheme.onSurface,
                                  label: 'VALOR DA COBRANÇA',
                                  alignment: CrossAxisAlignment.center,
                                ),
                                if (_viewModel.selectedItemsCount > 0 ||
                                    (_viewModel.productsSubtotalCents > 0 &&
                                        _viewModel.manualCents > 0)) ...<Widget>[
                                  const SizedBox(height: AppSizes.s12),
                                  Wrap(
                                    spacing: AppSizes.s8,
                                    runSpacing: AppSizes.s4,
                                    alignment: WrapAlignment.center,
                                    children: <Widget>[
                                      if (_viewModel.selectedItemsCount > 0)
                                        _SummaryPill(
                                          label:
                                              '${_viewModel.selectedItemsCount} ${_viewModel.selectedItemsCount == 1 ? 'produto' : 'produtos'}: ${Util.formatarCentavos(_viewModel.productsSubtotalCents)}',
                                        ),
                                      if (_viewModel.manualCents > 0 &&
                                          _viewModel.productsSubtotalCents > 0)
                                        _SummaryPill(
                                          label:
                                              'Manual: ${Util.formatarCentavos(_viewModel.manualCents)}',
                                        ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSizes.s16),
                          // Seletor Calculadora vs Produtos
                          SegmentedButton<ChargeInputTab>(
                            segments: <ButtonSegment<ChargeInputTab>>[
                              const ButtonSegment<ChargeInputTab>(
                                value: ChargeInputTab.manual,
                                label: Text('Valor manual'),
                                icon: Icon(LucideIcons.calculator, size: 16),
                              ),
                              ButtonSegment<ChargeInputTab>(
                                value: ChargeInputTab.products,
                                label: Text(
                                  _viewModel.selectedItemsCount > 0
                                      ? 'Produtos (${_viewModel.selectedItemsCount})'
                                      : 'Produtos',
                                ),
                                icon: const Icon(LucideIcons.package, size: 16),
                              ),
                            ],
                            selected: <ChargeInputTab>{_viewModel.activeTab},
                            onSelectionChanged: (Set<ChargeInputTab> value) {
                              if (value.isNotEmpty) {
                                _viewModel.setActiveTab(value.first);
                              }
                            },
                          ),
                          const SizedBox(height: AppSizes.s16),
                          if (_viewModel.activeTab == ChargeInputTab.manual)
                            _ManualCalculatorPad(viewModel: _viewModel)
                          else
                            _ProductsPickerSection(
                              viewModel: _viewModel,
                              onOpenCatalog: () async {
                                await Rota.push(context, const ProductsScreen());
                                if (mounted) await _viewModel.load();
                              },
                            ),
                          const SizedBox(height: AppSizes.s16),
                          TextField(
                            controller: _viewModel.descriptionController,
                            textCapitalization: TextCapitalization.sentences,
                            maxLength: 40,
                            decoration: const InputDecoration(
                              labelText: 'Descrição / Observação (opcional)',
                              hintText: 'Ex: Pedido mesa 3, entrega rápida',
                              prefixIcon:
                                  Icon(LucideIcons.messageSquare, size: 18),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Rodapé fixo com CTA GERAR PIX
                    Container(
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.s16,
                        AppSizes.s12,
                        AppSizes.s16,
                        AppSizes.s16,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        border: Border(
                          top: BorderSide(color: scheme.outline, width: 1),
                        ),
                      ),
                      child: AppButton(
                        label: 'GERAR PIX',
                        icon: LucideIcons.qrCode,
                        isLoading: _viewModel.isGenerating,
                        onPressed:
                            _viewModel.canGenerate ? _generatePix : null,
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

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.s12,
        vertical: AppSizes.s4,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppSizes.radiusPill),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption(color: scheme.onSurfaceVariant),
      ),
    );
  }
}

class _ManualCalculatorPad extends StatelessWidget {
  const _ManualCalculatorPad({required this.viewModel});

  final NewChargeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    Widget keyButton({
      required String label,
      required VoidCallback onTap,
      IconData? icon,
      bool muted = false,
    }) {
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.s4),
          child: Material(
            color: muted ? scheme.surfaceContainerHighest : scheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusField),
              side: BorderSide(color: scheme.outline),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox(
                height: 54,
                child: Center(
                  child: icon != null
                      ? Icon(icon, size: 20, color: scheme.onSurface)
                      : Text(
                          label,
                          style: AppTextStyles.titleMedium(
                            color: scheme.onSurface,
                          ).copyWith(fontSize: 20),
                        ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              'Valor manual: ${Util.formatarCentavos(viewModel.manualCents)}',
              style: AppTextStyles.bodyMedium(color: scheme.onSurfaceVariant),
            ),
            if (viewModel.manualCents > 0)
              TextButton(
                onPressed: viewModel.clearManualAmount,
                child: const Text('Zerar manual'),
              ),
          ],
        ),
        const SizedBox(height: AppSizes.s4),
        Row(
          children: <Widget>[
            keyButton(label: '1', onTap: () => viewModel.appendDigit('1')),
            keyButton(label: '2', onTap: () => viewModel.appendDigit('2')),
            keyButton(label: '3', onTap: () => viewModel.appendDigit('3')),
          ],
        ),
        Row(
          children: <Widget>[
            keyButton(label: '4', onTap: () => viewModel.appendDigit('4')),
            keyButton(label: '5', onTap: () => viewModel.appendDigit('5')),
            keyButton(label: '6', onTap: () => viewModel.appendDigit('6')),
          ],
        ),
        Row(
          children: <Widget>[
            keyButton(label: '7', onTap: () => viewModel.appendDigit('7')),
            keyButton(label: '8', onTap: () => viewModel.appendDigit('8')),
            keyButton(label: '9', onTap: () => viewModel.appendDigit('9')),
          ],
        ),
        Row(
          children: <Widget>[
            keyButton(
              label: '00',
              muted: true,
              onTap: viewModel.appendDoubleZero,
            ),
            keyButton(label: '0', onTap: () => viewModel.appendDigit('0')),
            keyButton(
              label: 'Apagar',
              icon: LucideIcons.delete,
              muted: true,
              onTap: viewModel.backspaceDigit,
            ),
          ],
        ),
      ],
    );
  }
}

class _ProductsPickerSection extends StatelessWidget {
  const _ProductsPickerSection({
    required this.viewModel,
    required this.onOpenCatalog,
  });

  final NewChargeViewModel viewModel;
  final VoidCallback onOpenCatalog;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final List<ProductModel> products = viewModel.filteredProducts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TextField(
          controller: viewModel.productSearchController,
          onChanged: viewModel.setProductSearch,
          decoration: const InputDecoration(
            hintText: 'Buscar produto ativo...',
            prefixIcon: Icon(LucideIcons.search, size: 18),
          ),
        ),
        const SizedBox(height: AppSizes.s12),
        if (products.isEmpty)
          AppCard(
            child: EmptyStateWidget(
              icon: LucideIcons.package,
              title: 'Nenhum produto disponível',
              subtitle:
                  'Cadastre produtos para adicioná-los rapidamente ou use a aba "Valor manual".',
              actionLabel: 'Gerenciar produtos',
              onAction: onOpenCatalog,
            ),
          )
        else
          ...products.map((ProductModel product) {
            final int qty = viewModel.quantityOf(product.id);
            final bool selected = qty > 0;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.s8),
              child: AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.s16,
                  vertical: AppSizes.s12,
                ),
                borderColor:
                    selected ? scheme.primary.withValues(alpha: 0.7) : null,
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            product.name,
                            style: AppTextStyles.titleSmall(
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${product.category} • ${Util.formatarCentavos(product.priceCents)}',
                            style: AppTextStyles.caption(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSizes.s8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (selected) ...<Widget>[
                          IconButton.filledTonal(
                            onPressed: () => viewModel.decrementProduct(product),
                            tooltip: 'Diminuir quantidade',
                            style: IconButton.styleFrom(
                              minimumSize: const Size(36, 36),
                              backgroundColor: scheme.surfaceContainerHighest,
                            ),
                            icon: const Icon(LucideIcons.minus, size: 16),
                          ),
                          SizedBox(
                            width: 34,
                            child: Text(
                              '$qty',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.titleSmall(
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                        ],
                        IconButton.filled(
                          onPressed: () => viewModel.incrementProduct(product),
                          tooltip: 'Adicionar produto',
                          style: IconButton.styleFrom(
                            minimumSize: const Size(36, 36),
                            backgroundColor: isDark
                                ? AppColors.primaryBright
                                : AppColors.primary,
                            foregroundColor:
                                isDark ? AppColors.backgroundDark : Colors.white,
                          ),
                          icon: const Icon(LucideIcons.plus, size: 16),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
