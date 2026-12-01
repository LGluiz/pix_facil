import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pix_facil/core/navigation/rota.dart';
import 'package:pix_facil/core/pix/pix_key_type.dart';
import 'package:pix_facil/core/pix/pix_key_validator.dart';
import 'package:pix_facil/core/style/app_sizes.dart';
import 'package:pix_facil/core/style/app_text_styles.dart';
import 'package:pix_facil/core/util/pix_key_input_formatter.dart';
import 'package:pix_facil/core/util/util.dart';
import 'package:pix_facil/data/model/pix_profile_model.dart';
import 'package:pix_facil/ui/dialog/adaptive_modal.dart';
import 'package:pix_facil/ui/widget/app_button.dart';
import 'package:uuid/uuid.dart';

class PixProfileFormViewModel extends ChangeNotifier {
  PixProfileFormViewModel({PixProfileModel? initial})
      : _editingId = initial?.id,
        _createdAt = initial?.createdAt,
        _keyType = initial?.keyType ?? PixKeyType.cpf,
        _isDefault = initial?.isDefault ?? true,
        labelController = TextEditingController(text: initial?.label ?? ''),
        pixKeyController = TextEditingController(
          text: initial == null
              ? ''
              : PixKeyInputFormatter.format(initial.keyType, initial.pixKey),
        ),
        merchantNameController =
            TextEditingController(text: initial?.merchantName ?? ''),
        merchantCityController =
            TextEditingController(text: initial?.merchantCity ?? '');

  final String? _editingId;
  final DateTime? _createdAt;
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController labelController;
  final TextEditingController pixKeyController;
  final TextEditingController merchantNameController;
  final TextEditingController merchantCityController;

  PixKeyType _keyType;
  bool _isDefault;

  PixKeyType get keyType => _keyType;
  bool get isDefault => _isDefault;
  bool get isEditing => _editingId != null;

  void setKeyType(PixKeyType type) {
    if (_keyType == type) return;
    _keyType = type;
    pixKeyController.clear();
    notifyListeners();
  }

  void setIsDefault(bool value) {
    if (_isDefault == value) return;
    _isDefault = value;
    notifyListeners();
  }

  TextInputType get keyKeyboardType {
    return switch (_keyType) {
      PixKeyType.cpf || PixKeyType.cnpj || PixKeyType.phone =>
        TextInputType.phone,
      PixKeyType.email => TextInputType.emailAddress,
      PixKeyType.random => TextInputType.text,
    };
  }

  String? validatePixKey(String? value) {
    return PixKeyValidator.validate(_keyType, value ?? '');
  }

  PixProfileModel? buildProfile() {
    if (!(formKey.currentState?.validate() ?? false)) {
      return null;
    }

    final String label = labelController.text.trim();
    final String merchantName = merchantNameController.text.trim();
    final String merchantCity = merchantCityController.text.trim();
    final String normalizedKey =
        PixKeyValidator.normalize(_keyType, pixKeyController.text);

    return PixProfileModel(
      id: _editingId ?? const Uuid().v4(),
      label: label.isEmpty ? merchantName : label,
      keyType: _keyType,
      pixKey: normalizedKey,
      merchantName: merchantName,
      merchantCity: merchantCity,
      isDefault: _isDefault,
      createdAt: _createdAt ?? DateTime.now(),
    );
  }

  @override
  void dispose() {
    labelController.dispose();
    pixKeyController.dispose();
    merchantNameController.dispose();
    merchantCityController.dispose();
    super.dispose();
  }
}

/// Formulário adaptativo para cadastrar ou editar um perfil/chave Pix (RF01–RF04).
class PixProfileFormDialog extends StatefulWidget {
  const PixProfileFormDialog({
    super.key,
    this.initial,
  });

  final PixProfileModel? initial;

  static Future<PixProfileModel?> open(
    BuildContext context, {
    PixProfileModel? initial,
  }) {
    return showAdaptiveModal<PixProfileModel>(
      context: context,
      title: initial == null ? 'Nova chave Pix' : 'Editar chave Pix',
      routeName: 'pix_profile_form_screen',
      builder: (_) => PixProfileFormDialog(initial: initial),
    );
  }

  @override
  State<PixProfileFormDialog> createState() => _PixProfileFormDialogState();
}

class _PixProfileFormDialogState extends State<PixProfileFormDialog> {
  late final PixProfileFormViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = PixProfileFormViewModel(initial: widget.initial);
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
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Tipo de chave',
                style: AppTextStyles.bodyMedium(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSizes.s8),
              Wrap(
                spacing: AppSizes.s8,
                runSpacing: AppSizes.s8,
                children: PixKeyType.values.map((PixKeyType type) {
                  final bool selected = _viewModel.keyType == type;
                  return ChoiceChip(
                    label: Text(type.label),
                    selected: selected,
                    onSelected: (_) => _viewModel.setKeyType(type),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSizes.s16),
              TextFormField(
                key: ValueKey<String>(
                  'profile_pix_key_${_viewModel.keyType.code}',
                ),
                controller: _viewModel.pixKeyController,
                keyboardType: _viewModel.keyKeyboardType,
                inputFormatters: <TextInputFormatter>[
                  PixKeyInputFormatter(_viewModel.keyType),
                ],
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Chave Pix (${_viewModel.keyType.label})',
                  hintText: _viewModel.keyType.hint,
                  prefixIcon: const Icon(LucideIcons.keyRound, size: 18),
                ),
                validator: _viewModel.validatePixKey,
              ),
              const SizedBox(height: AppSizes.s16),
              TextFormField(
                controller: _viewModel.merchantNameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                maxLength: 25,
                decoration: const InputDecoration(
                  labelText: 'Nome do recebedor',
                  hintText: 'Ex: Maria Silva ou Café da Praça',
                  prefixIcon: Icon(LucideIcons.user, size: 18),
                  helperText: 'Exibido no aplicativo bancário do pagador (até 25 chars).',
                ),
                validator: (String? v) => Util.validarObrigatorio(
                  v,
                  mensagem: 'Informe o nome do recebedor',
                ),
              ),
              const SizedBox(height: AppSizes.s12),
              TextFormField(
                controller: _viewModel.merchantCityController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                maxLength: 15,
                decoration: const InputDecoration(
                  labelText: 'Cidade',
                  hintText: 'Ex: São Paulo',
                  prefixIcon: Icon(LucideIcons.mapPin, size: 18),
                ),
                validator: (String? v) => Util.validarObrigatorio(
                  v,
                  mensagem: 'Informe a cidade do recebedor',
                ),
              ),
              const SizedBox(height: AppSizes.s12),
              TextFormField(
                controller: _viewModel.labelController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Apelido do perfil (opcional)',
                  hintText: 'Ex: Loja Principal, Conta Pessoal',
                  prefixIcon: Icon(LucideIcons.tag, size: 18),
                ),
              ),
              const SizedBox(height: AppSizes.s12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _viewModel.isDefault,
                onChanged: _viewModel.setIsDefault,
                title: Text(
                  'Definir como chave padrão',
                  style: AppTextStyles.bodyMedium(color: scheme.onSurface),
                ),
                subtitle: Text(
                  'Selecionada automaticamente ao iniciar novas cobranças.',
                  style: AppTextStyles.caption(color: scheme.onSurfaceVariant),
                ),
              ),
              const SizedBox(height: AppSizes.s20),
              AppButton(
                label: _viewModel.isEditing ? 'Salvar alterações' : 'Cadastrar chave Pix',
                icon: LucideIcons.check,
                onPressed: () {
                  final PixProfileModel? profile = _viewModel.buildProfile();
                  if (profile != null) {
                    Rota.pop<PixProfileModel>(context, profile);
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
