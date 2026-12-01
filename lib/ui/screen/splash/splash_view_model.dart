import 'package:flutter/foundation.dart';
import 'package:pix_facil/core/service/app_dependencies.dart';
import 'package:pix_facil/data/repository/pix_profile_repository.dart';
import 'package:pix_facil/ui/screen/settings/theme_view_model.dart';

enum SplashDestination { none, onboarding, home }

/// ViewModel de inicialização do aplicativo (banco SQLite + tema + roteamento inicial).
class SplashViewModel extends ChangeNotifier {
  SplashViewModel({PixProfileRepository? pixProfileRepository, ThemeViewModel? themeViewModel})
    : _pixProfileRepository = pixProfileRepository ?? AppDependencies.instance.pixProfileRepository,
      _themeViewModel = themeViewModel ?? AppDependencies.instance.themeViewModel;

  final PixProfileRepository _pixProfileRepository;
  final ThemeViewModel _themeViewModel;

  bool _isLoading = true;
  SplashDestination _destination = SplashDestination.none;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  SplashDestination get destination => _destination;
  String? get errorMessage => _errorMessage;

  Future<SplashDestination> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _themeViewModel.load();
      final bool hasProfile = await _pixProfileRepository.hasAnyProfile();
      _destination = hasProfile ? SplashDestination.home : SplashDestination.onboarding;
      return _destination;
    } catch (e) {
      _errorMessage = 'Não foi possível inicializar o armazenamento local.';
      return SplashDestination.none;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
