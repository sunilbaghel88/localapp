import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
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
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _CompactLanguageChip(
            label: l10n.languageEnglish,
            selected: locale.locale.languageCode == 'en',
            onTap: () =>
                context.read<LocaleProvider>().setLocale(const Locale('en')),
          ),
          const SizedBox(width: 6),
          _CompactLanguageChip(
            label: l10n.languageHindi,
            selected: locale.locale.languageCode == 'hi',
            onTap: () =>
                context.read<LocaleProvider>().setLocale(const Locale('hi')),
          ),
        ],
      );
    }

    return ListTile(
      leading: const Icon(Icons.language, color: AppColors.navy),
      title: Text(
        l10n.language,
        style: const TextStyle(
          color: AppColors.text,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: _LanguageSegmentedControl(
        englishLabel: l10n.languageEnglish,
        hindiLabel: l10n.languageHindi,
        isHindi: locale.isHindi,
        onEnglish: () =>
            context.read<LocaleProvider>().setLocale(const Locale('en')),
        onHindi: () =>
            context.read<LocaleProvider>().setLocale(const Locale('hi')),
      ),
    );
  }
}

class _LanguageSegmentedControl extends StatelessWidget {
  const _LanguageSegmentedControl({
    required this.englishLabel,
    required this.hindiLabel,
    required this.isHindi,
    required this.onEnglish,
    required this.onHindi,
  });

  final String englishLabel;
  final String hindiLabel;
  final bool isHindi;
  final VoidCallback onEnglish;
  final VoidCallback onHindi;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LanguageSegment(
              label: englishLabel,
              selected: !isHindi,
              onTap: onEnglish,
            ),
            _LanguageSegment(
              label: hindiLabel,
              selected: isHindi,
              onTap: onHindi,
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageSegment extends StatelessWidget {
  const _LanguageSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.navy : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.navy,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactLanguageChip extends StatelessWidget {
  const _CompactLanguageChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.navy : AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.navy : AppColors.border,
            ),
          ),
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.navy,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
