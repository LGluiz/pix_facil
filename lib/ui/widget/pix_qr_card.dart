import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pix_facil/core/pix/pix_key_validator.dart';
import 'package:pix_facil/core/style/app_colors.dart';
import 'package:pix_facil/core/style/app_sizes.dart';
import 'package:pix_facil/core/style/app_text_styles.dart';
import 'package:pix_facil/core/util/util.dart';
import 'package:pix_facil/data/model/transaction_model.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Cartão de QR Code Pix de alto contraste (sempre fundo branco para leitura confiável
/// por câmeras bancárias tanto no tema claro quanto no escuro) pronto para compartilhamento.
class PixQrCard extends StatelessWidget {
  const PixQrCard({
    super.key,
    required this.transaction,
    this.repaintKey,
  });

  final TransactionModel transaction;
  final GlobalKey? repaintKey;

  @override
  Widget build(BuildContext context) {
    final Widget card = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.s24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusCard),
        border: Border.all(color: AppColors.borderLight, width: 1.2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(AppSizes.s8),
                decoration: BoxDecoration(
                  color: AppColors.successLightBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  LucideIcons.qrCode,
                  color: AppColors.primary,
                  size: 18,
                ),
              ),
              const SizedBox(width: AppSizes.s8),
              Text(
                'Pix Fácil',
                style: AppTextStyles.titleMedium(
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.s16),
          Text(
            Util.formatarCentavos(transaction.totalCents),
            style: AppTextStyles.moneyHero(color: AppColors.textPrimaryLight),
          ),
          const SizedBox(height: AppSizes.s4),
          Text(
            'VALOR DA COBRANÇA',
            style: AppTextStyles.overline(color: AppColors.textSecondaryLight),
          ),
          const SizedBox(height: AppSizes.s20),
          Container(
            padding: const EdgeInsets.all(AppSizes.s12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppSizes.radiusField),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: QrImageView(
              data: transaction.payload,
              version: QrVersions.auto,
              size: 224,
              backgroundColor: Colors.white,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: AppColors.textPrimaryLight,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: AppColors.textPrimaryLight,
              ),
              errorCorrectionLevel: QrErrorCorrectLevel.M,
            ),
          ),
          const SizedBox(height: AppSizes.s16),
          Text(
            transaction.receiverMerchantName,
            textAlign: TextAlign.center,
            style: AppTextStyles.titleSmall(color: AppColors.textPrimaryLight),
          ),
          const SizedBox(height: AppSizes.s4),
          Text(
            '${transaction.receiverMerchantCity} • '
            '${PixKeyValidator.formatForDisplay(transaction.receiverKeyType, transaction.receiverPixKey)}',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption(color: AppColors.textSecondaryLight),
          ),
          if (transaction.description != null &&
              transaction.description!.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSizes.s8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.s12,
                vertical: AppSizes.s4 + 2,
              ),
              decoration: BoxDecoration(
                color: AppColors.backgroundLight,
                borderRadius: BorderRadius.circular(AppSizes.radiusPill),
              ),
              child: Text(
                transaction.description!,
                textAlign: TextAlign.center,
                style: AppTextStyles.caption(color: AppColors.textSecondaryLight),
              ),
            ),
          ],
        ],
      ),
    );

    if (repaintKey == null) return card;
    return RepaintBoundary(key: repaintKey, child: card);
  }
}
