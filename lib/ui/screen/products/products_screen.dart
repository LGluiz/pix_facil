import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pix_facil/core/navigation/rota.dart';
import 'package:pix_facil/core/style/app_sizes.dart';
import 'package:pix_facil/core/style/app_text_styles.dart';
import 'package:pix_facil/core/util/util.dart';
import 'package:pix_facil/data/model/product_model.dart';
import 'package:pix_facil/ui/dialog/confirm_action_dialog.dart';
import 'package:pix_facil/ui/dialog/product_form_dialog.dart';
import 'package:pix_facil/ui/screen/products/products_view_model.dart';
import 'package:pix_facil/ui/widget/android_safe_area.dart';
import 'package:pix_facil/ui/widget/app_card.dart';
import 'package:pix_facil/ui/widget/empty_state_widget.dart';
import 'package:pix_facil/ui/widget/money_display.dart';

/// Tela de gerenciamento do catálogo de produtos (RF05–RF07).
class ProductsScreen extends StatefulWidget with RouteName {
  const ProductsScreen({
    super.key,
    this.embedded = false,
    this.refreshToken = 0,
  });

  final bool embedded;
  final int refreshToken;

  @override
  String get rota => 'products_screen';

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final ProductsViewModel _viewModel = ProductsViewModel();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _viewModel.load());
  }

  @override
  void didUpdateWidget(covariant ProductsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) {
      _viewModel.load();
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openForm({ProductModel? initial}) async {
    final ProductModel? result =
        await ProductFormDialog.open(context, initial: initial);
    if (result == null || !mounted) return;

    final bool ok = await _viewModel.saveProduct(result);
    if (!mounted) return;

    if (ok) {
      Util.showSnackBar(
        context,
        initial == null
            ? 'Produto cadastrado com sucesso'
            : 'Produto atualizado',
      );
    } else if (_viewModel.errorMessage != null) {
      Util.showSnackBar(context, _viewModel.errorMessage!, isError: true);
    }
  }

  Future<void> _toggleActive(ProductModel product) async {
    final bool ok = await _viewModel.toggleActive(product);
    if (!mounted) return;
    if (ok) {
      Util.showSnackBar(
        context,
        product.isActive ? 'Produto desativado' : 'Produto ativado',
      );
    }
  }

  Future<void> _deleteProduct(ProductModel product) async {
    final bool confirm = await ConfirmActionDialog.open(
      context,
      title: 'Excluir produto?',
      message:
          'O produto "${product.name}" será removido do catálogo. '
          'Cobranças anteriores no histórico não serão alteradas.',
      confirmLabel: 'Excluir',
      isDestructive: true,
    );
    if (!confirm || !mounted) return;

    final bool ok = await _viewModel.deleteProduct(product.id);
    if (!mounted) return;
    if (ok) {
      Util.showSnackBar(context, 'Produto excluído');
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
        title: const Text('Produtos'),
        actions: <Widget>[
          IconButton(
            onPressed: _viewModel.load,
            tooltip: 'Atualizar',
            icon: const Icon(LucideIcons.refreshCw, size: 20),
          ),
          const SizedBox(width: AppSizes.s4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_products_${widget.embedded}',
        onPressed: () => _openForm(),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        icon: const Icon(LucideIcons.plus),
        label: const Text('Novo produto'),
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
                final List<ProductModel> products = _viewModel.filteredProducts;

                return Column(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.s16,
                        AppSizes.s8,
                        AppSizes.s16,
                        AppSizes.s8,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          TextField(
                            controller: _viewModel.searchController,
                            onChanged: _viewModel.setSearchQuery,
                            decoration: const InputDecoration(
                              hintText: 'Buscar por nome ou categoria...',
                              prefixIcon: Icon(LucideIcons.search, size: 18),
                            ),
                          ),
                          const SizedBox(height: AppSizes.s12),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: <Widget>[
                                ChoiceChip(
                                  label: const Text('Todos'),
                                  selected:
                                      _viewModel.filter == ProductFilter.all,
                                  onSelected: (_) =>
                                      _viewModel.setFilter(ProductFilter.all),
                                ),
                                const SizedBox(width: AppSizes.s8),
                                ChoiceChip(
                                  label: const Text('Ativos'),
                                  selected:
                                      _viewModel.filter == ProductFilter.active,
                                  onSelected: (_) => _viewModel
                                      .setFilter(ProductFilter.active),
                                ),
                                const SizedBox(width: AppSizes.s8),
                                ChoiceChip(
                                  label: const Text('Inativos'),
                                  selected: _viewModel.filter ==
                                      ProductFilter.inactive,
                                  onSelected: (_) => _viewModel
                                      .setFilter(ProductFilter.inactive),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _viewModel.isLoading && _viewModel.totalCount == 0
                          ? const Center(child: CircularProgressIndicator())
                          : products.isEmpty
                              ? EmptyStateWidget(
                                  icon: LucideIcons.package,
                                  title: _viewModel.totalCount == 0
                                      ? 'Nenhum produto cadastrado'
                                      : 'Nenhum produto encontrado',
                                  subtitle: _viewModel.totalCount == 0
                                      ? 'Cadastre seus produtos ou serviços para agilizar cobranças. Você também pode cobrar valores manuais sem cadastrar produtos.'
                                      : 'Tente ajustar o filtro ou o termo de busca.',
                                  actionLabel: _viewModel.totalCount == 0
                                      ? 'Cadastrar produto'
                                      : null,
                                  onAction: _viewModel.totalCount == 0
                                      ? () => _openForm()
                                      : null,
                                )
                              : RefreshIndicator(
                                  onRefresh: _viewModel.load,
                                  child: ListView.separated(
                                    padding: const EdgeInsets.fromLTRB(
                                      AppSizes.s16,
                                      AppSizes.s8,
                                      AppSizes.s16,
                                      96,
                                    ),
                                    itemCount: products.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: AppSizes.s12),
                                    itemBuilder:
                                        (BuildContext context, int index) {
                                      final ProductModel product =
                                          products[index];
                                      return Opacity(
                                        opacity: product.isActive ? 1.0 : 0.62,
                                        child: AppCard(
                                          onTap: () =>
                                              _openForm(initial: product),
                                          child: Row(
                                            children: <Widget>[
                                              Container(
                                                width: 42,
                                                height: 42,
                                                decoration: BoxDecoration(
                                                  color: scheme
                                                      .surfaceContainerHighest,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Icon(
                                                  LucideIcons.package,
                                                  size: 20,
                                                  color: product.isActive
                                                      ? scheme.primary
                                                      : scheme.onSurfaceVariant,
                                                ),
                                              ),
                                              const SizedBox(
                                                width: AppSizes.s12,
                                              ),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: <Widget>[
                                                    Text(
                                                      product.name,
                                                      style: AppTextStyles
                                                          .titleSmall(
                                                        color: scheme.onSurface,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Row(
                                                      children: <Widget>[
                                                        Text(
                                                          product.category,
                                                          style: AppTextStyles
                                                              .caption(
                                                            color: scheme
                                                                .onSurfaceVariant,
                                                          ),
                                                        ),
                                                        if (!product
                                                            .isActive) ...<Widget>[
                                                          const SizedBox(
                                                            width: AppSizes.s8,
                                                          ),
                                                          Text(
                                                            '• Inativo',
                                                            style: AppTextStyles
                                                                .caption(
                                                              color:
                                                                  scheme.error,
                                                            ),
                                                          ),
                                                        ],
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: AppSizes.s8),
                                              MoneyDisplay(
                                                cents: product.priceCents,
                                                size: MoneyDisplaySize.medium,
                                                color: scheme.primary,
                                              ),
                                              PopupMenuButton<String>(
                                                icon: Icon(
                                                  LucideIcons.ellipsisVertical,
                                                  size: 18,
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                ),
                                                onSelected: (String value) {
                                                  if (value == 'edit') {
                                                    _openForm(initial: product);
                                                  } else if (value ==
                                                      'toggle') {
                                                    _toggleActive(product);
                                                  } else if (value ==
                                                      'delete') {
                                                    _deleteProduct(product);
                                                  }
                                                },
                                                itemBuilder: (_) =>
                                                    <PopupMenuEntry<String>>[
                                                  const PopupMenuItem<String>(
                                                    value: 'edit',
                                                    child: Text('Editar'),
                                                  ),
                                                  PopupMenuItem<String>(
                                                    value: 'toggle',
                                                    child: Text(
                                                      product.isActive
                                                          ? 'Desativar'
                                                          : 'Ativar',
                                                    ),
                                                  ),
                                                  const PopupMenuItem<String>(
                                                    value: 'delete',
                                                    child: Text('Excluir'),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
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
