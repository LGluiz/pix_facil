import 'package:flutter/material.dart';
import 'package:pix_facil/core/service/app_dependencies.dart';
import 'package:pix_facil/core/service/qr_share_service.dart';
import 'package:pix_facil/data/model/transaction_model.dart';
import 'package:pix_facil/data/repository/transaction_repository.dart';

/// ViewModel da tela de Resultado Pix (QR Code, Copia e Cola, compartilhamento e status manual).
class PixResultViewModel extends ChangeNotifier {
  PixResultViewModel({
    required TransactionModel initialTransaction,
    TransactionRepository? transactionRepository,
  })  : _transaction = initialTransaction,
        _transactionRepository = transactionRepository ??
            AppDependencies.instance.transactionRepository;

  final TransactionRepository _transactionRepository;

  TransactionModel _transaction;
  bool _isUpdatingStatus = false;
  bool _isSharing = false;
  String? _errorMessage;

  TransactionModel get transaction => _transaction;
  bool get isUpdatingStatus => _isUpdatingStatus;
  bool get isSharing => _isSharing;
  String? get errorMessage => _errorMessage;

  Future<bool> markAsPaid() async {
    _isUpdatingStatus = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final TransactionModel? updated =
          await _transactionRepository.markAsPaid(_transaction.id);
      if (updated != null) {
        _transaction = updated;
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Erro ao marcar cobrança como paga.';
      return false;
    } finally {
      _isUpdatingStatus = false;
      notifyListeners();
    }
  }

  Future<bool> cancelCharge() async {
    _isUpdatingStatus = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final TransactionModel? updated =
          await _transactionRepository.cancel(_transaction.id);
      if (updated != null) {
        _transaction = updated;
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Erro ao cancelar cobrança.';
      return false;
    } finally {
      _isUpdatingStatus = false;
      notifyListeners();
    }
  }

  Future<void> shareQrCode(GlobalKey repaintBoundaryKey) async {
    _isSharing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await QrShareService.shareQrCode(
        repaintBoundaryKey: repaintBoundaryKey,
        transaction: _transaction,
      );
    } catch (e) {
      _errorMessage = 'Não foi possível compartilhar o QR Code.';
    } finally {
      _isSharing = false;
      notifyListeners();
    }
  }
}
