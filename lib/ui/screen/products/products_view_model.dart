import 'package:flutter/material.dart';
import 'package:pix_facil/core/service/app_dependencies.dart';
import 'package:pix_facil/data/model/product_model.dart';
import 'package:pix_facil/data/repository/product_repository.dart';

enum ProductFilter { all, active, inactive }

/// ViewModel do catálogo de produtos (RF05–RF07).
class ProductsViewModel extends ChangeNotifier {
  ProductsViewModel({ProductRepository? repository})
      : _repository = repository ?? AppDependencies.instance.productRepository;

  final ProductRepository _repository;
  final TextEditingController searchController = TextEditingController();

  List<ProductModel> _products = <ProductModel>[];
  ProductFilter _filter = ProductFilter.all;
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  ProductFilter get filter => _filter;
  String? get errorMessage => _errorMessage;
  int get totalCount => _products.length;

  List<ProductModel> get filteredProducts {
    return _products.where((ProductModel product) {
      final bool matchesStatus = switch (_filter) {
        ProductFilter.all => true,
        ProductFilter.active => product.isActive,
        ProductFilter.inactive => !product.isActive,
      };
      if (!matchesStatus) return false;

      if (_searchQuery.isEmpty) return true;
      final String q = _searchQuery.toLowerCase();
      return product.name.toLowerCase().contains(q) ||
          product.category.toLowerCase().contains(q);
    }).toList();
  }

  void setFilter(ProductFilter filter) {
    if (_filter == filter) return;
    _filter = filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query.trim();
    notifyListeners();
  }

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _repository.getAll();
    } catch (e) {
      _errorMessage = 'Erro ao carregar produtos.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveProduct(ProductModel product) async {
    try {
      await _repository.save(product);
      await load();
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao salvar produto.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleActive(ProductModel product) async {
    try {
      await _repository.setActive(product.id, !product.isActive);
      await load();
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao atualizar status do produto.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProduct(String id) async {
    try {
      await _repository.delete(id);
      await load();
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao excluir produto.';
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
