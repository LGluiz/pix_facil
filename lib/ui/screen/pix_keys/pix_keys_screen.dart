import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pix_facil/core/navigation/rota.dart';
import 'package:pix_facil/core/pix/pix_key_validator.dart';
import 'package:pix_facil/core/style/app_colors.dart';
import 'package:pix_facil/core/style/app_sizes.dart';
import 'package:pix_facil/core/style/app_text_styles.dart';
import 'package:pix_facil/core/util/util.dart';
import 'package:pix_facil/data/model/pix_profile_model.dart';
import 'package:pix_facil/ui/dialog/confirm_action_dialog.dart';
import 'package:pix_facil/ui/dialog/pix_profile_form_dialog.dart';
import 'package:pix_facil/ui/screen/pix_keys/pix_keys_view_model.dart';
import 'package:pix_facil/ui/widget/android_safe_area.dart';
import 'package:pix_facil/ui/widget/app_card.dart';
import 'package:pix_facil/ui/widget/empty_state_widget.dart';

/// Tela de gerenciamento de perfis e chaves Pix (RF01–RF04).
class PixKeysScreen extends StatefulWidget with RouteName {
  const PixKeysScreen({
    super.key,
    this.embedded = false,
    this.refreshToken = 0,
    this.onDataChanged,
  });

  final bool embedded;
  final int refreshToken;
  final VoidCallback? onDataChanged;

  @override
  String get rota => 'pix_keys_screen';

  @override
  State<PixKeysScreen> createState() => _PixKeysScreenState();
}

class _PixKeysScreenState extends State<PixKeysScreen> {
  final PixKeysViewModel _viewModel = PixKeysViewModel();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _viewModel.load());
  }

  @override
  void didUpdateWidget(covariant PixKeysScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) {
      _viewModel.load();
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openForm({PixProfileModel? initial}) async {
    final PixProfileModel? result =
        await PixProfileFormDialog.open(context, initial: initial);
    if (result == null || !mounted) return;

    final bool ok = await _viewModel.saveProfile(result);
    if (!mounted) return;

    if (ok) {
      widget.onDataChanged?.call();
      Util.showSnackBar(
        context,
        initial == null
            ? 'Chave Pix cadastrada com sucesso'
            : 'Chave Pix atualizada',
      );
    } else if (_viewModel.errorMessage != null) {
      Util.showSnackBar(context, _viewModel.errorMessage!, isError: true);
    }
  }

  Future<void> _setDefault(PixProfileModel profile) async {
    final bool ok = await _viewModel.setDefault(profile.id);
    if (!mounted) return;
    if (ok) {
      widget.onDataChanged?.call();
      Util.showSnackBar(context, '"${profile.label}" definida como chave padrão');
    }
  }

  Future<void> _deleteProfile(PixProfileModel profile) async {
    final bool confirm = await ConfirmActionDialog.open(
      context,
      title: 'Excluir chave Pix?',
      message:
          'A chave "${profile.label}" será removida do seu aparelho. '
          'Cobranças já registradas no histórico preservam os dados do recebedor.',
      confirmLabel: 'Excluir',
      isDestructive: true,
    );
    if (!confirm || !mounted) return;

    final bool ok = await _viewModel.deleteProfile(profile.id);
    if (!mounted) return;
    if (ok) {
      widget.onDataChanged?.call();
      Util.showSnackBar(context, 'Chave Pix excluída');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.embedded,
        leading: widget.embedded
            ? null
            : IconButton(
                icon: const Icon(LucideIcons.arrowLeft),
                tooltip: 'Voltar',
                onPressed: () => Rota.pop(context),
              ),
        title: const Text('Chaves Pix'),
        actions: <Widget>[
          IconButton(
            onPressed: _viewModel.load,
            tooltip: 'Atualizar',
            icon: const Icon(LucideIcons.refreshCw, size: 20),
          ),
          const SizedBox(width: AppSizes.s4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_pix_keys_${widget.embedded}',
        onPressed: () => _openForm(),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        icon: const Icon(LucideIcons.plus),
        label: const Text('Nova chave'),
      ),
      body: AndroidSafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: ListenableBuilder(
              listenable: _viewModel,
              builder: (BuildContext context, _) {
                if (_viewModel.isLoading && _viewModel.profiles.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (_viewModel.profiles.isEmpty) {
                  return EmptyStateWidget(
                    icon: LucideIcons.keyRound,
                    title: 'Nenhuma chave Pix cadastrada',
                    subtitle:
                        'Cadastre pelo menos uma chave Pix para gerar QR Codes de cobrança.',
                    actionLabel: 'Cadastrar chave Pix',
                    onAction: () => _openForm(),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _viewModel.load,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.s16,
                      AppSizes.s8,
                      AppSizes.s16,
                      96,
                    ),
                    itemCount: _viewModel.profiles.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSizes.s12),
                    itemBuilder: (BuildContext context, int index) {
                      final PixProfileModel profile = _viewModel.profiles[index];
                      return AppCard(
                        borderColor: profile.isDefault
                            ? scheme.primary.withValues(alpha: 0.7)
                            : null,
                        onTap: () => _openForm(initial: profile),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: profile.isDefault
                                        ? (isDark
                                            ? AppColors.successDarkBg
                                            : AppColors.successLightBg)
                                        : scheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    LucideIcons.keyRound,
                                    size: 20,
                                    color: profile.isDefault
                                        ? scheme.primary
                                        : scheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: AppSizes.s12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Row(
                                        children: <Widget>[
                                          Flexible(
                                            child: Text(
                                              profile.label,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTextStyles.titleSmall(
                                                color: scheme.onSurface,
                                              ),
                                            ),
                                          ),
                                          if (profile.isDefault) ...<Widget>[
                                            const SizedBox(width: AppSizes.s8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: AppSizes.s8,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: isDark
                                                    ? AppColors.successDarkBg
                                                    : AppColors.successLightBg,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  AppSizes.radiusPill,
                                                ),
                                              ),
                                              child: Text(
                                                'Padrão',
                                                style: AppTextStyles.caption(
                                                  color: scheme.primary,
                                                ).copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${profile.merchantName} • ${profile.merchantCity}',
                                        style: AppTextStyles.caption(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  icon: Icon(
                                    LucideIcons.ellipsisVertical,
                                    size: 18,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                  onSelected: (String value) {
                                    if (value == 'default') {
                                      _setDefault(profile);
                                    } else if (value == 'edit') {
                                      _openForm(initial: profile);
                                    } else if (value == 'copy') {
                                      Util.copiarParaAreaDeTransferencia(
                                        context,
                                        profile.pixKey,
                                        mensagem: 'Chave Pix copiada',
                                      );
                                    } else if (value == 'delete') {
                                      _deleteProfile(profile);
                                    }
                                  },
                                  itemBuilder: (_) => <PopupMenuEntry<String>>[
                                    if (!profile.isDefault)
                                      const PopupMenuItem<String>(
                                        value: 'default',
                                        child: Text('Definir como padrão'),
                                      ),
                                    const PopupMenuItem<String>(
                                      value: 'copy',
                                      child: Text('Copiar chave'),
                                    ),
                                    const PopupMenuItem<String>(
                                      value: 'edit',
                                      child: Text('Editar'),
                                    ),
                                    const PopupMenuItem<String>(
                                      value: 'delete',
                                      child: Text('Excluir'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSizes.s12),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSizes.s12,
                                vertical: AppSizes.s8,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: <Widget>[
                                  Text(
                                    '${profile.keyType.label}: ',
                                    style: AppTextStyles.caption(
                                      color: scheme.onSurfaceVariant,
                                    ).copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Expanded(
                                    child: Text(
                                      PixKeyValidator.formatForDisplay(
                                        profile.keyType,
                                        profile.pixKey,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.caption(
                                        color: scheme.onSurface,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
