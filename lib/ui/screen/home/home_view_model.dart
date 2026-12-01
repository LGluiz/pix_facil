import 'package:flutter/foundation.dart';
import 'package:pix_facil/core/service/app_dependencies.dart';
import 'package:pix_facil/data/model/pix_profile_model.dart';
import 'package:pix_facil/data/model/transaction_model.dart';
import 'package:pix_facil/data/repository/pix_profile_repository.dart';
import 'package:pix_facil/data/repository/transaction_repository.dart';

/// ViewModel principal da Home (resumo financeiro, perfil padrão, recentes e abas).
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    PixProfileRepository? pixProfileRepository,
    TransactionRepository? transactionRepository,
  })  : _pixProfileRepository =
            pixProfileRepository ?? AppDependencies.instance.pixProfileRepository,
        _transactionRepository = transactionRepository ??
            AppDependencies.instance.transactionRepository;

  final PixProfileRepository _pixProfileRepository;
  final TransactionRepository _transactionRepository;

  int _selectedTab = 0;
  int _refreshToken = 0;
  PixProfileModel? _defaultProfile;
  TransactionSummary _summary = const TransactionSummary();
  List<TransactionModel> _recentTransactions = <TransactionModel>[];
  bool _isLoading = false;

  int get selectedTab => _selectedTab;
  int get refreshToken => _refreshToken;
  PixProfileModel? get defaultProfile => _defaultProfile;
  TransactionSummary get summary => _summary;
  List<TransactionModel> get recentTransactions =>
      List<TransactionModel>.unmodifiable(_recentTransactions);
  bool get isLoading => _isLoading;

  void selectTab(int index) {
    if (_selectedTab == index) return;
    _selectedTab = index;
    _refreshToken++;
    notifyListeners();
    if (index == 0) {
      loadDashboard();
    }
  }

  Future<void> loadDashboard({bool notifyTabs = false}) async {
    _isLoading = true;
    if (notifyTabs) {
      _refreshToken++;
    }
    notifyListeners();

    try {
      final List<Object?> results = await Future.wait<Object?>(<Future<Object?>>[
        _pixProfileRepository.getDefault(),
        _transactionRepository.getSummary(),
        _transactionRepository.getAll(limit: 5),
      ]);
      _defaultProfile = results[0] as PixProfileModel?;
      _summary = results[1] as TransactionSummary;
      _recentTransactions = results[2] as List<TransactionModel>;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
