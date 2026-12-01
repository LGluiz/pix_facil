import 'package:flutter/material.dart';
import 'package:pix_facil/core/pix/pix_payload_builder.dart';
import 'package:pix_facil/core/service/app_dependencies.dart';
import 'package:pix_facil/core/util/util.dart';
import 'package:pix_facil/data/model/pix_profile_model.dart';
import 'package:pix_facil/data/model/product_model.dart';
import 'package:pix_facil/data/model/transaction_item_model.dart';
import 'package:pix_facil/data/model/transaction_model.dart';
import 'package:pix_facil/data/model/transaction_status.dart';
import 'package:pix_facil/data/repository/pix_profile_repository.dart';
import 'package:pix_facil/data/repository/product_repository.dart';
import 'package:pix_facil/data/repository/transaction_repository.dart';
import 'package:uuid/uuid.dart';

enum ChargeInputTab { manual, products }

/// ViewModel de montagem de cobrança Pix (produtos + calculadora manual em centavos).
class NewChargeViewModel extends ChangeNotifier {
  NewChargeViewModel({
    PixProfileRepository? pixProfileRepository,
    ProductRepository? productRepository,
    TransactionRepository? transactionRepository,
  })  : _pixProfileRepository =
            pixProfileRepository ?? AppDependencies.instance.pixProfileRepository,
        _productRepository =
            productRepository ?? AppDependencies.instance.productRepository,
        _transactionRepository = transactionRepository ??
            AppDependencies.instance.transactionRepository;

  final PixProfileRepository _pixProfileRepository;
  final ProductRepository _productRepository;
  final TransactionRepository _transactionRepository;

  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController productSearchController = TextEditingController();

  List<PixProfileModel> _profiles = <PixProfileModel>[];
  List<ProductModel> _products = <ProductModel>[];
  PixProfileModel? _selectedProfile;
  ChargeInputTab _activeTab = ChargeInputTab.manual;
  String _productSearch = '';

  /// Quantidades selecionadas por `productId`.
  final Map<String, int> _quantities = <String, int>{};

  /// Valor manual digitado na calculadora (em centavos inteiros).
  int _manualCents = 0;

  bool _isLoading = false;
  bool _isGenerating = false;
  String? _errorMessage;

  List<PixProfileModel> get profiles =>
      List<PixProfileModel>.unmodifiable(_profiles);
  PixProfileModel? get selectedProfile => _selectedProfile;
  ChargeInputTab get activeTab => _activeTab;
  int get manualCents => _manualCents;
  bool get isLoading => _isLoading;
  bool get isGenerating => _isGenerating;
  String? get errorMessage => _errorMessage;

  List<ProductModel> get filteredProducts {
    if (_productSearch.isEmpty) {
      return List<ProductModel>.unmodifiable(_products);
    }
    final String q = _productSearch.toLowerCase();
    return _products
        .where(
          (ProductModel p) =>
              p.name.toLowerCase().contains(q) ||
              p.category.toLowerCase().contains(q),
        )
        .toList();
  }

  int quantityOf(String productId) => _quantities[productId] ?? 0;

  int get selectedItemsCount {
    int total = 0;
    for (final int qty in _quantities.values) {
      total += qty;
    }
    return total;
  }

  /// Soma dos produtos selecionados estritamente em centavos inteiros (RNF05).
  int get productsSubtotalCents {
    int sum = 0;
    for (final ProductModel product in _products) {
      final int qty = _quantities[product.id] ?? 0;
      if (qty > 0) {
        sum += product.priceCents * qty;
      }
    }
    return sum;
  }

  /// Valor total da cobrança em centavos inteiros (`produtos + valor manual`).
  int get totalCents => productsSubtotalCents + _manualCents;

  bool get canGenerate =>
      !_isGenerating && _selectedProfile != null && totalCents > 0;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profiles = await _pixProfileRepository.getAll();
      _products = await _productRepository.getAll(onlyActive: true);

      if (_profiles.isNotEmpty) {
        _selectedProfile = _profiles.firstWhere(
          (PixProfileModel p) => p.isDefault,
          orElse: () => _profiles.first,
        );
      } else {
        _selectedProfile = null;
      }
    } catch (e) {
      _errorMessage = 'Erro ao carregar chaves e produtos.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setActiveTab(ChargeInputTab tab) {
    if (_activeTab == tab) return;
    _activeTab = tab;
    notifyListeners();
  }

  void selectProfile(PixProfileModel profile) {
    if (_selectedProfile == profile) return;
    _selectedProfile = profile;
    notifyListeners();
  }

  void setProductSearch(String value) {
    _productSearch = value.trim();
    notifyListeners();
  }

  void incrementProduct(ProductModel product) {
    _quantities[product.id] = (_quantities[product.id] ?? 0) + 1;
    notifyListeners();
  }

  void decrementProduct(ProductModel product) {
    final int current = _quantities[product.id] ?? 0;
    if (current <= 1) {
      _quantities.remove(product.id);
    } else {
      _quantities[product.id] = current - 1;
    }
    notifyListeners();
  }

  /// Entrada de dígito na calculadora em centavos (ex: digitar 2, 4, 0, 0 => R$ 24,00).
  void appendDigit(String digit) {
    final int? parsed = int.tryParse(digit);
    if (parsed == null) return;
    // Limite seguro de até R$ 999.999,99 (99.999.999 centavos)
    if (_manualCents > 9999999) return;
    _manualCents = (_manualCents * 10) + parsed;
    notifyListeners();
  }

  void appendDoubleZero() {
    if (_manualCents == 0 || _manualCents > 999999) return;
    _manualCents = _manualCents * 100;
    notifyListeners();
  }

  void backspaceDigit() {
    _manualCents = _manualCents ~/ 10;
    notifyListeners();
  }

  void clearManualAmount() {
    if (_manualCents == 0) return;
    _manualCents = 0;
    notifyListeners();
  }

  void setManualCents(int cents) {
    if (cents < 0) return;
    _manualCents = cents;
    notifyListeners();
  }

  void clearAll() {
    _quantities.clear();
    _manualCents = 0;
    descriptionController.clear();
    notifyListeners();
  }

  /// Gera payload Pix validado (EMVCo + CRC16) e persiste a cobrança com
  /// snapshot imutável do recebedor e dos itens históricos.
  Future<TransactionModel?> generateCharge() async {
    final PixProfileModel? profile = _selectedProfile;
    if (profile == null) {
      _errorMessage = 'Selecione uma chave Pix para gerar a cobrança.';
      notifyListeners();
      return null;
    }

    final int total = totalCents;
    if (total <= 0) {
      _errorMessage = 'Informe um valor ou selecione ao menos um produto.';
      notifyListeners();
      return null;
    }

    _isGenerating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final Uuid uuid = const Uuid();
      final String txId = uuid.v4();
      final String shortTxRef =
          'PF${txId.replaceAll('-', '').substring(0, 18).toUpperCase()}';
      final String? description = Util.textoOuNulo(descriptionController.text);

      final String payload = PixPayloadBuilder.build(
        PixPayloadRequest(
          pixKey: profile.pixKey,
          keyType: profile.keyType,
          merchantName: profile.merchantName,
          merchantCity: profile.merchantCity,
          amountCents: total,
          txId: shortTxRef,
          description: description,
        ),
      );

      final List<TransactionItemModel> items = <TransactionItemModel>[];
      for (final ProductModel product in _products) {
        final int qty = _quantities[product.id] ?? 0;
        if (qty > 0) {
          items.add(
            TransactionItemModel(
              id: uuid.v4(),
              transactionId: txId,
              productId: product.id,
              productName: product.name,
              unitPriceCents: product.priceCents,
              quantity: qty,
              subtotalCents: product.priceCents * qty,
            ),
          );
        }
      }

      // Quando o usuário mistura produtos + valor manual adicional, preserva o lançamento extra.
      if (_manualCents > 0 && items.isNotEmpty) {
        items.add(
          TransactionItemModel(
            id: uuid.v4(),
            transactionId: txId,
            productId: null,
            productName: 'Valor manual adicional',
            unitPriceCents: _manualCents,
            quantity: 1,
            subtotalCents: _manualCents,
          ),
        );
      }

      final TransactionModel transaction = TransactionModel(
        id: txId,
        pixProfileId: profile.id,
        receiverLabel: profile.label,
        receiverKeyType: profile.keyType,
        receiverPixKey: profile.pixKey,
        receiverMerchantName: profile.merchantName,
        receiverMerchantCity: profile.merchantCity,
        totalCents: total,
        payload: payload,
        status: TransactionStatus.pending,
        description: description,
        createdAt: DateTime.now(),
        paidAt: null,
        items: items,
      );

      await _transactionRepository.create(transaction);
      return transaction;
    } on PixPayloadException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (e) {
      _errorMessage = 'Não foi possível gerar a cobrança Pix.';
      return null;
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    descriptionController.dispose();
    productSearchController.dispose();
    super.dispose();
  }
}
