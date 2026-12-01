import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pix_facil/core/style/app_colors.dart';
import 'package:pix_facil/core/style/app_sizes.dart';
import 'package:pix_facil/core/style/app_text_styles.dart';
import 'package:pix_facil/data/model/transaction_status.dart';

/// Selo visual de status da cobrança Pix (Pendente, Pago manualmente, Cancelado).
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
  });

  final TransactionStatus status;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final (Color bg, Color fg, IconData icon) = switch (status) {
      TransactionStatus.paid => (
        isDark ? AppColors.successDarkBg : AppColors.successLightBg,
        isDark ? AppColors.primaryBright : AppColors.primaryDark,
        LucideIcons.circleCheck,
      ),
      TransactionStatus.pending => (
        isDark ? AppColors.warningDarkBg : AppColors.warningLightBg,
        isDark ? AppColors.warningBright : AppColors.warning,
        LucideIcons.clock,
      ),
      TransactionStatus.cancelled => (
        isDark ? AppColors.errorDarkBg : AppColors.errorLightBg,
        isDark ? AppColors.errorBright : AppColors.error,
        LucideIcons.circleX,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.s12,
        vertical: AppSizes.s4 + 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSizes.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: AppSizes.s4 + 2),
          Text(
            status.label,
            style: AppTextStyles.caption(color: fg).copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
