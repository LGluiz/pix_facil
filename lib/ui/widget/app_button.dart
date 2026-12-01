import 'package:flutter/material.dart';
import 'package:pix_facil/core/style/app_colors.dart';
import 'package:pix_facil/core/style/app_sizes.dart';
import 'package:pix_facil/core/style/app_text_styles.dart';

enum AppButtonVariant { primary, secondary, outlined, destructive }

/// Botão oficial do Pix Fácil com altura mínima de 52px e ícone Lucide opcional.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final VoidCallback? effectiveOnPressed = isLoading ? null : onPressed;

    final Widget content = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (isLoading)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(_foregroundColor(scheme, isDark)),
            ),
          )
        else if (icon != null)
          Icon(icon, size: 19),
        if (isLoading || icon != null) const SizedBox(width: AppSizes.s8),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ],
    );

    final ButtonStyle style = switch (variant) {
      AppButtonVariant.primary => ElevatedButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        overlayColor: AppColors.primaryDark.withValues(alpha: 0.25),
        minimumSize: Size(fullWidth ? double.infinity : 0, AppSizes.buttonMinHeight),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusField),
        ),
        elevation: 0,
        textStyle: AppTextStyles.button(color: scheme.onPrimary),
      ),
      AppButtonVariant.secondary => ElevatedButton.styleFrom(
        backgroundColor: isDark ? AppColors.surfaceVariantDark : AppColors.secondary,
        foregroundColor: Colors.white,
        minimumSize: Size(fullWidth ? double.infinity : 0, AppSizes.buttonMinHeight),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusField),
        ),
        elevation: 0,
        textStyle: AppTextStyles.button(color: Colors.white),
      ),
      AppButtonVariant.outlined => OutlinedButton.styleFrom(
        foregroundColor: scheme.onSurface,
        side: BorderSide(color: scheme.outline, width: 1.3),
        minimumSize: Size(fullWidth ? double.infinity : 0, AppSizes.buttonMinHeight),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusField),
        ),
        textStyle: AppTextStyles.button(color: scheme.onSurface),
      ),
      AppButtonVariant.destructive => OutlinedButton.styleFrom(
        foregroundColor: scheme.error,
        side: BorderSide(color: scheme.error.withValues(alpha: 0.55), width: 1.3),
        minimumSize: Size(fullWidth ? double.infinity : 0, AppSizes.buttonMinHeight),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusField),
        ),
        textStyle: AppTextStyles.button(color: scheme.error),
      ),
    };

    if (variant == AppButtonVariant.outlined ||
        variant == AppButtonVariant.destructive) {
      return OutlinedButton(
        onPressed: effectiveOnPressed,
        style: style,
        child: content,
      );
    }

    return ElevatedButton(
      onPressed: effectiveOnPressed,
      style: style,
      child: content,
    );
  }

  Color _foregroundColor(ColorScheme scheme, bool isDark) {
    return switch (variant) {
      AppButtonVariant.primary => scheme.onPrimary,
      AppButtonVariant.secondary => Colors.white,
      AppButtonVariant.outlined => scheme.onSurface,
      AppButtonVariant.destructive => scheme.error,
    };
  }
}
