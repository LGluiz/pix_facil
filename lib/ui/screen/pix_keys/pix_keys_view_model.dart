import 'package:flutter/foundation.dart';
import 'package:pix_facil/core/service/app_dependencies.dart';
import 'package:pix_facil/data/model/pix_profile_model.dart';
import 'package:pix_facil/data/repository/pix_profile_repository.dart';

/// ViewModel de gerenciamento de chaves/perfis Pix (RF01–RF04).
class PixKeysViewModel extends ChangeNotifier {
  PixKeysViewModel({PixProfileRepository? repository})
      : _repository =
            repository ?? AppDependencies.instance.pixProfileRepository;

  final PixProfileRepository _repository;

  List<PixProfileModel> _profiles = <PixProfileModel>[];
  bool _isLoading = false;
  String? _errorMessage;

  List<PixProfileModel> get profiles => List<PixProfileModel>.unmodifiable(_profiles);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profiles = await _repository.getAll();
    } catch (e) {
      _errorMessage = 'Erro ao carregar chaves Pix.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveProfile(PixProfileModel profile) async {
    try {
      await _repository.save(profile);
      await load();
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao salvar chave Pix.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> setDefault(String id) async {
    try {
      await _repository.setDefault(id);
      await load();
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao definir chave padrão.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProfile(String id) async {
    try {
      await _repository.delete(id);
      await load();
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao excluir chave Pix.';
      notifyListeners();
      return false;
    }
  }
}
