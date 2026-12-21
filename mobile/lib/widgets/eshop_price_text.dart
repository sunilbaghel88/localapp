import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// Customer-facing e-shop price. Hidden prices show a placeholder.
class EshopPriceText extends StatelessWidget {
  static String placeholder(BuildContext context) =>
      context.l10n.atTheTimeOfOrder;

  const EshopPriceText({
    super.key,
    required this.visible,
    required this.price,
    this.compareAt,
    this.style,
    this.compareStyle,
  });

  final bool visible;
  final String price;
  final String? compareAt;
  final TextStyle? style;
  final TextStyle? compareStyle;

  @override
  Widget build(BuildContext context) {
    final resolvedStyle = style ?? const TextStyle(fontWeight: FontWeight.bold);
    if (!visible) {
      return Text(
        placeholder(context),
        style: resolvedStyle,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      );
    }
    if (compareAt == null) {
      return Text(price, style: resolvedStyle);
    }
    return Row(
      children: [
        Text(price, style: resolvedStyle),
        const SizedBox(width: 6),
        Text(compareAt!, style: compareStyle),
      ],
    );
  }
}
