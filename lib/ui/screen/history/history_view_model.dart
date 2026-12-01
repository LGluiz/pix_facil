import 'package:flutter/foundation.dart';
import 'package:pix_facil/core/service/app_dependencies.dart';
import 'package:pix_facil/data/model/transaction_model.dart';
import 'package:pix_facil/data/model/transaction_status.dart';
import 'package:pix_facil/data/repository/transaction_repository.dart';

/// ViewModel do histórico de cobranças Pix (RF14–RF20).
class HistoryViewModel extends ChangeNotifier {
  HistoryViewModel({TransactionRepository? repository})
      : _repository =
            repository ?? AppDependencies.instance.transactionRepository;

  final TransactionRepository _repository;

  List<TransactionModel> _transactions = <TransactionModel>[];
  TransactionStatus? _statusFilter;
  bool _isLoading = false;
  String? _errorMessage;

  List<TransactionModel> get transactions =>
      List<TransactionModel>.unmodifiable(_transactions);
  TransactionStatus? get statusFilter => _statusFilter;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> setStatusFilter(TransactionStatus? status) async {
    if (_statusFilter == status) return;
    _statusFilter = status;
    notifyListeners();
    await load();
  }

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _transactions = await _repository.getAll(status: _statusFilter);
    } catch (e) {
      _errorMessage = 'Erro ao carregar histórico de cobranças.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteCancelled(String id) async {
    try {
      final bool deleted = await _repository.deleteCancelled(id);
      if (deleted) {
        await load();
      } else {
        _errorMessage = 'Apenas cobranças canceladas podem ser excluídas.';
        notifyListeners();
      }
      return deleted;
    } catch (e) {
      _errorMessage = 'Erro ao excluir cobrança.';
      notifyListeners();
      return false;
    }
  }
}
