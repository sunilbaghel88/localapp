import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// English product name with the saved Hindi name underneath.
class ProductNameText extends StatelessWidget {
  const ProductNameText(
    this.name, {
    super.key,
    this.hindi,
    this.style,
    this.hindiStyle,
    this.maxLines = 2,
    this.hindiMaxLines = 2,
    this.overflow = TextOverflow.ellipsis,
    this.textAlign,
    this.showEnglish = true,
    this.englishUpperCase = false,
  });

  final String name;
  final String? hindi;
  final TextStyle? style;
  final TextStyle? hindiStyle;
  final int maxLines;
  final int hindiMaxLines;
  final TextOverflow overflow;
  final TextAlign? textAlign;
  final bool showEnglish;
  final bool englishUpperCase;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final hindiText = _visibleHindi(hindi, trimmed);
    final display = isHindiLocale(context) ? (hindiText ?? trimmed) : trimmed;
    if (display.isEmpty) return const SizedBox.shrink();
    return Text(
      englishUpperCase ? display.toUpperCase() : display,
      style: style,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
    );
  }

  static String? _visibleHindi(String? hindi, String english) {
    final value = hindi?.trim() ?? '';
    if (value.isEmpty || value.toLowerCase() == english.toLowerCase()) {
      return null;
    }
    return value;
  }
}
