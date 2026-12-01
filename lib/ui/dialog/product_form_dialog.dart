import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pix_facil/core/navigation/rota.dart';
import 'package:pix_facil/core/style/app_sizes.dart';
import 'package:pix_facil/core/style/app_text_styles.dart';
import 'package:pix_facil/core/util/currency_input_formatter.dart';
import 'package:pix_facil/core/util/util.dart';
import 'package:pix_facil/data/model/product_model.dart';
import 'package:pix_facil/ui/dialog/adaptive_modal.dart';
import 'package:pix_facil/ui/widget/app_button.dart';
import 'package:uuid/uuid.dart';

class ProductFormViewModel extends ChangeNotifier {
  ProductFormViewModel({ProductModel? initial})
      : _editingId = initial?.id,
        _createdAt = initial?.createdAt,
        _isActive = initial?.isActive ?? true,
        nameController = TextEditingController(text: initial?.name ?? ''),
        categoryController =
            TextEditingController(text: initial?.category ?? 'Geral'),
        priceController = TextEditingController(
          text: Util.formatarCentavos(initial?.priceCents ?? 0),
        );

  static const List<String> suggestedCategories = <String>[
    'Geral',
    'Alimentos',
    'Bebidas',
    'Serviços',
    'Roupas',
    'Acessórios',
  ];

  final String? _editingId;
  final DateTime? _createdAt;
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController nameController;
  final TextEditingController categoryController;
  final TextEditingController priceController;

  bool _isActive;

  bool get isActive => _isActive;
  bool get isEditing => _editingId != null;

  void setIsActive(bool value) {
    if (_isActive == value) return;
    _isActive = value;
    notifyListeners();
  }

  void selectCategory(String category) {
    categoryController.text = category;
    notifyListeners();
  }

  String? validatePrice(String? value) {
    final int cents = Util.parseCentavos(value);
    if (cents <= 0) {
      return 'Informe um preço maior que R\$ 0,00';
    }
    return null;
  }

  ProductModel? buildProduct() {
    if (!(formKey.currentState?.validate() ?? false)) {
      return null;
    }

    final String name = nameController.text.trim();
    final String category = Util.textoOuNulo(categoryController.text) ?? 'Geral';
    final int priceCents = Util.parseCentavos(priceController.text);

    return ProductModel(
      id: _editingId ?? const Uuid().v4(),
      name: name,
      priceCents: priceCents,
      category: category,
      isActive: _isActive,
      createdAt: _createdAt ?? DateTime.now(),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    categoryController.dispose();
    priceController.dispose();
    super.dispose();
  }
}

/// Formulário adaptativo para cadastrar ou editar um produto com preço em centavos (RF05–RF07).
class ProductFormDialog extends StatefulWidget {
  const ProductFormDialog({
    super.key,
    this.initial,
  });

  final ProductModel? initial;

  static Future<ProductModel?> open(
    BuildContext context, {
    ProductModel? initial,
  }) {
    return showAdaptiveModal<ProductModel>(
      context: context,
      title: initial == null ? 'Novo produto' : 'Editar produto',
      routeName: 'product_form_screen',
      builder: (_) => ProductFormDialog(initial: initial),
    );
  }

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  late final ProductFormViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ProductFormViewModel(initial: widget.initial);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (BuildContext context, _) {
        return Form(
          key: _viewModel.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextFormField(
                controller: _viewModel.nameController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nome do produto ou serviço',
                  hintText: 'Ex: Café Expresso, Corte Masculino',
                  prefixIcon: Icon(LucideIcons.package, size: 18),
                ),
                validator: (String? v) => Util.validarObrigatorio(
                  v,
                  mensagem: 'Informe o nome do produto',
                ),
              ),
              const SizedBox(height: AppSizes.s16),
              TextFormField(
                controller: _viewModel.priceController,
                keyboardType: TextInputType.number,
                inputFormatters: <CurrencyInputFormatter>[
                  CurrencyInputFormatter(),
                ],
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Preço unitário',
                  hintText: 'R\$ 0,00',
                  prefixIcon: Icon(LucideIcons.banknote, size: 18),
                ),
                validator: _viewModel.validatePrice,
              ),
              const SizedBox(height: AppSizes.s16),
              TextFormField(
                controller: _viewModel.categoryController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  hintText: 'Ex: Alimentos, Serviços',
                  prefixIcon: Icon(LucideIcons.tag, size: 18),
                ),
              ),
              const SizedBox(height: AppSizes.s8),
              Wrap(
                spacing: AppSizes.s8,
                runSpacing: AppSizes.s8,
                children: ProductFormViewModel.suggestedCategories
                    .map((String cat) {
                  return ActionChip(
                    label: Text(cat),
                    onPressed: () => _viewModel.selectCategory(cat),
                  );
                }).toList(),
              ),
              if (_viewModel.isEditing) ...<Widget>[
                const SizedBox(height: AppSizes.s12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _viewModel.isActive,
                  onChanged: _viewModel.setIsActive,
                  title: Text(
                    'Produto ativo no catálogo',
                    style: AppTextStyles.bodyMedium(color: scheme.onSurface),
                  ),
                  subtitle: Text(
                    'Produtos inativos não aparecem na tela de nova cobrança.',
                    style: AppTextStyles.caption(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
              const SizedBox(height: AppSizes.s20),
              AppButton(
                label: _viewModel.isEditing
                    ? 'Salvar alterações'
                    : 'Cadastrar produto',
                icon: LucideIcons.check,
                onPressed: () {
                  final ProductModel? product = _viewModel.buildProduct();
                  if (product != null) {
                    Rota.pop<ProductModel>(context, product);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
