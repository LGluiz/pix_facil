import 'package:flutter/material.dart';
import 'package:pix_facil/core/style/app_text_styles.dart';
import 'package:pix_facil/core/util/util.dart';

enum MoneyDisplaySize { hero, large, medium }

/// Exibe valores monetários com destaque tipográfico a partir de centavos inteiros.
class MoneyDisplay extends StatelessWidget {
  const MoneyDisplay({
    super.key,
    required this.cents,
    this.size = MoneyDisplaySize.large,
    this.color,
    this.label,
    this.alignment = CrossAxisAlignment.start,
  });

  final int cents;
  final MoneyDisplaySize size;
  final Color? color;
  final String? label;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color valueColor = color ?? scheme.onSurface;

    final TextStyle style = switch (size) {
      MoneyDisplaySize.hero => AppTextStyles.moneyHero(color: valueColor),
      MoneyDisplaySize.large => AppTextStyles.moneyLarge(color: valueColor),
      MoneyDisplaySize.medium => AppTextStyles.moneyMedium(color: valueColor),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignment,
      children: <Widget>[
        Text(
          Util.formatarCentavos(cents),
          style: style,
        ),
        if (label != null) ...<Widget>[
          const SizedBox(height: 4),
          Text(
            label!.toUpperCase(),
            style: AppTextStyles.overline(color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}
