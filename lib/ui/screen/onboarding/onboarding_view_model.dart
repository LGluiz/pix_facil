import 'package:flutter/material.dart';
import 'package:pix_facil/core/pix/pix_key_type.dart';
import 'package:pix_facil/core/pix/pix_key_validator.dart';
import 'package:pix_facil/core/service/app_dependencies.dart';
import 'package:pix_facil/data/model/pix_profile_model.dart';
import 'package:pix_facil/data/repository/pix_profile_repository.dart';
import 'package:uuid/uuid.dart';

/// ViewModel do Onboarding (primeiro acesso e cadastro da primeira chave Pix).
class OnboardingViewModel extends ChangeNotifier {
  OnboardingViewModel({PixProfileRepository? pixProfileRepository})
      : _pixProfileRepository =
            pixProfileRepository ?? AppDependencies.instance.pixProfileRepository;

  final PixProfileRepository _pixProfileRepository;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController merchantNameController = TextEditingController();
  final TextEditingController merchantCityController = TextEditingController();
  final TextEditingController pixKeyController = TextEditingController();
  final TextEditingController labelController = TextEditingController();

  PixKeyType _keyType = PixKeyType.cpf;
  bool _isSaving = false;
  String? _errorMessage;

  PixKeyType get keyType => _keyType;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  TextInputType get keyKeyboardType {
    return switch (_keyType) {
      PixKeyType.cpf || PixKeyType.cnpj || PixKeyType.phone =>
        TextInputType.phone,
      PixKeyType.email => TextInputType.emailAddress,
      PixKeyType.random => TextInputType.text,
    };
  }

  void setKeyType(PixKeyType type) {
    if (_keyType == type) return;
    _keyType = type;
    pixKeyController.clear();
    notifyListeners();
  }

  String? validatePixKey(String? value) {
    return PixKeyValidator.validate(_keyType, value ?? '');
  }

  Future<bool> saveInitialProfile() async {
    if (!(formKey.currentState?.validate() ?? false)) {
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final String merchantName = merchantNameController.text.trim();
      final String merchantCity = merchantCityController.text.trim();
      final String label = labelController.text.trim();
      final String normalizedKey =
          PixKeyValidator.normalize(_keyType, pixKeyController.text);

      final PixProfileModel profile = PixProfileModel(
        id: const Uuid().v4(),
        label: label.isEmpty ? merchantName : label,
        keyType: _keyType,
        pixKey: normalizedKey,
        merchantName: merchantName,
        merchantCity: merchantCity,
        isDefault: true,
        createdAt: DateTime.now(),
      );

      await _pixProfileRepository.save(profile);
      return true;
    } catch (e) {
      _errorMessage = 'Erro ao salvar perfil do recebedor.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    merchantNameController.dispose();
    merchantCityController.dispose();
    pixKeyController.dispose();
    labelController.dispose();
    super.dispose();
  }
}
