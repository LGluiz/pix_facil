import 'package:flutter/foundation.dart';
import 'package:pix_facil/core/service/app_dependencies.dart';
import 'package:pix_facil/data/model/transaction_model.dart';
import 'package:pix_facil/data/repository/transaction_repository.dart';

/// ViewModel da tela de Detalhes da Cobrança (RF15–RF20).
class ChargeDetailViewModel extends ChangeNotifier {
  ChargeDetailViewModel({
    required this.transactionId,
    TransactionRepository? repository,
  }) : _repository =
            repository ?? AppDependencies.instance.transactionRepository;

  final String transactionId;
  final TransactionRepository _repository;

  TransactionModel? _transaction;
  bool _isLoading = false;
  bool _isUpdating = false;
  String? _errorMessage;

  TransactionModel? get transaction => _transaction;
  bool get isLoading => _isLoading;
  bool get isUpdating => _isUpdating;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _transaction = await _repository.getById(transactionId);
      if (_transaction == null) {
        _errorMessage = 'Cobrança não encontrada.';
      }
    } catch (e) {
      _errorMessage = 'Erro ao carregar detalhes da cobrança.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> markAsPaid() async {
    _isUpdating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _transaction = await _repository.markAsPaid(transactionId);
      return _transaction != null;
    } catch (e) {
      _errorMessage = 'Erro ao atualizar status da cobrança.';
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  Future<bool> markAsPending() async {
    _isUpdating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _transaction = await _repository.markAsPending(transactionId);
      return _transaction != null;
    } catch (e) {
      _errorMessage = 'Erro ao reabrir cobrança.';
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  Future<bool> cancelCharge() async {
    _isUpdating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _transaction = await _repository.cancel(transactionId);
      return _transaction != null;
    } catch (e) {
      _errorMessage = 'Erro ao cancelar cobrança.';
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  Future<bool> deleteCancelled() async {
    _isUpdating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final bool deleted = await _repository.deleteCancelled(transactionId);
      if (deleted) {
        _transaction = null;
      } else {
        _errorMessage = 'Apenas cobranças canceladas podem ser excluídas.';
      }
      return deleted;
    } catch (e) {
      _errorMessage = 'Erro ao excluir cobrança.';
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }
}
