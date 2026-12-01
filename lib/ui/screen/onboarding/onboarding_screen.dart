import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pix_facil/core/navigation/rota.dart';
import 'package:pix_facil/core/pix/pix_key_type.dart';
import 'package:pix_facil/core/style/app_colors.dart';
import 'package:pix_facil/core/style/app_sizes.dart';
import 'package:pix_facil/core/style/app_text_styles.dart';
import 'package:pix_facil/core/util/pix_key_input_formatter.dart';
import 'package:pix_facil/core/util/util.dart';
import 'package:pix_facil/ui/screen/home/home_screen.dart';
import 'package:pix_facil/ui/screen/onboarding/onboarding_view_model.dart';
import 'package:pix_facil/ui/widget/android_safe_area.dart';
import 'package:pix_facil/ui/widget/app_button.dart';
import 'package:pix_facil/ui/widget/app_card.dart';

/// Tela de primeiro acesso: cadastro do recebedor e primeira chave Pix (RF01–RF03).
class OnboardingScreen extends StatefulWidget with RouteName {
  const OnboardingScreen({super.key});

  @override
  String get rota => 'onboarding_screen';

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final OnboardingViewModel _viewModel = OnboardingViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final bool saved = await _viewModel.saveInitialProfile();
    if (!mounted) return;

    if (saved) {
      await Rota.pushAndRemoveUntil(context, const HomeScreen());
    } else if (_viewModel.errorMessage != null) {
      Util.showSnackBar(context, _viewModel.errorMessage!, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final EdgeInsets systemPadding = MediaQuery.paddingOf(context);
    final double topPadding = (Util.isAndroid ? 0.0 : systemPadding.top) + AppSizes.s32;
    final double bottomPadding = (Util.isAndroid ? 0.0 : systemPadding.bottom) + AppSizes.s24;

    return Scaffold(
      body: AndroidSafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(AppSizes.s24, topPadding, AppSizes.s24, bottomPadding),
              child: ListenableBuilder(
                listenable: _viewModel,
                builder: (BuildContext context, _) {
                  return Form(
                    key: _viewModel.formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(14)),
                              child: const Icon(LucideIcons.qrCode, color: Colors.white, size: 26),
                            ),
                            const SizedBox(width: AppSizes.s12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text('Pix Fácil', style: AppTextStyles.titleLarge(color: scheme.onSurface)),
                                Text('Cobrar nunca foi tão simples.', style: AppTextStyles.caption(color: scheme.onSurfaceVariant)),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.s24),
                        Text('Configure seu recebimento', style: AppTextStyles.titleLarge(color: scheme.onSurface)),
                        const SizedBox(height: AppSizes.s8),
                        Text(
                          'Cadastre os dados do recebedor e sua primeira chave Pix. '
                          'Tudo fica salvo apenas no seu aparelho e funciona 100% offline.',
                          style: AppTextStyles.body(color: scheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: AppSizes.s24),
                        AppCard(
                          padding: const EdgeInsets.all(AppSizes.s20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              TextFormField(
                                controller: _viewModel.merchantNameController,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                maxLength: 25,
                                decoration: const InputDecoration(labelText: 'Nome do recebedor', hintText: 'Ex: João da Silva ou Loja Centro', prefixIcon: Icon(LucideIcons.user, size: 18)),
                                validator: (String? v) => Util.validarObrigatorio(v, mensagem: 'Informe o nome do recebedor'),
                              ),
                              const SizedBox(height: AppSizes.s12),
                              TextFormField(
                                controller: _viewModel.merchantCityController,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                maxLength: 15,
                                decoration: const InputDecoration(labelText: 'Cidade', hintText: 'Ex: Belo Horizonte', prefixIcon: Icon(LucideIcons.mapPin, size: 18)),
                                validator: (String? v) => Util.validarObrigatorio(v, mensagem: 'Informe a cidade'),
                              ),
                              const SizedBox(height: AppSizes.s16),
                              Text('Tipo da chave Pix', style: AppTextStyles.bodyMedium(color: scheme.onSurfaceVariant)),
                              const SizedBox(height: AppSizes.s8),
                              Wrap(
                                spacing: AppSizes.s8,
                                runSpacing: AppSizes.s8,
                                children: PixKeyType.values.map((PixKeyType type) {
                                  return ChoiceChip(label: Text(type.label), selected: _viewModel.keyType == type, onSelected: (_) => _viewModel.setKeyType(type));
                                }).toList(),
                              ),
                              const SizedBox(height: AppSizes.s16),
                              TextFormField(
                                key: ValueKey<String>(
                                  'onboarding_pix_key_${_viewModel.keyType.code}',
                                ),
                                controller: _viewModel.pixKeyController,
                                keyboardType: _viewModel.keyKeyboardType,
                                inputFormatters: <TextInputFormatter>[
                                  PixKeyInputFormatter(_viewModel.keyType),
                                ],
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText:
                                      'Chave Pix (${_viewModel.keyType.label})',
                                  hintText: _viewModel.keyType.hint,
                                  prefixIcon: const Icon(
                                    LucideIcons.keyRound,
                                    size: 18,
                                  ),
                                ),
                                validator: _viewModel.validatePixKey,
                              ),
                              const SizedBox(height: AppSizes.s16),
                              TextFormField(
                                controller: _viewModel.labelController,
                                textCapitalization: TextCapitalization.sentences,
                                textInputAction: TextInputAction.done,
                                decoration: const InputDecoration(labelText: 'Apelido do perfil (opcional)', hintText: 'Ex: Principal, Balcão, Pessoal', prefixIcon: Icon(LucideIcons.tag, size: 18)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSizes.s16),
                        AppCard(
                          backgroundColor: scheme.surfaceContainerHighest,
                          padding: const EdgeInsets.all(AppSizes.s16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Icon(LucideIcons.shieldCheck, size: 20, color: scheme.primary),
                              const SizedBox(width: AppSizes.s12),
                              Expanded(
                                child: Text(
                                  'O Pix Fácil nunca solicita senhas bancárias, '
                                  'dados de cartão ou acesso à sua conta. Ele gera '
                                  'QR Codes Pix estáticos localmente no seu dispositivo.',
                                  style: AppTextStyles.caption(color: scheme.onSurfaceVariant),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSizes.s24),
                        AppButton(label: 'Começar a cobrar', icon: LucideIcons.arrowRight, isLoading: _viewModel.isSaving, onPressed: _submit),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
