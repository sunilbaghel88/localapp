import 'package:flutter/widgets.dart';

import 'generated/app_localizations.dart';

export 'generated/app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

bool isHindiLocale(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'hi';

String localizedProductName(
  BuildContext context, {
  required String name,
  String? nameHi,
}) {
  final hindi = (nameHi ?? '').trim();
  if (isHindiLocale(context) && hindi.isNotEmpty) {
    return hindi;
  }
  return name;
}
