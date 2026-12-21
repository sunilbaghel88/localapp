import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../providers/locale_provider.dart';

class LanguageSwitcher extends StatelessWidget {
  const LanguageSwitcher({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    final l10n = context.l10n;

    if (compact) {
      return SegmentedButton<String>(
        segments: [
          ButtonSegment(value: 'en', label: Text(l10n.languageEnglish)),
          ButtonSegment(value: 'hi', label: Text(l10n.languageHindi)),
        ],
        selected: {locale.locale.languageCode},
        onSelectionChanged: (value) {
          context.read<LocaleProvider>().setLocale(Locale(value.first));
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: const Icon(Icons.language),
          title: Text(l10n.language),
          subtitle: Text(
            locale.isHindi ? l10n.languageHindi : l10n.languageEnglish,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'en', label: Text(l10n.languageEnglish)),
              ButtonSegment(value: 'hi', label: Text(l10n.languageHindi)),
            ],
            selected: {locale.locale.languageCode},
            onSelectionChanged: (value) {
              context.read<LocaleProvider>().setLocale(Locale(value.first));
            },
          ),
        ),
      ],
    );
  }
}
