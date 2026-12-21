import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/l10n.dart';

Locale currentAppLocale = const Locale('en');

AppLocalizations get currentL10n => lookupAppLocalizations(currentAppLocale);

class LocaleProvider with ChangeNotifier {
  static const _prefsKey = 'app_locale';

  Locale _locale = const Locale('en');
  bool _loaded = false;

  Locale get locale => _locale;
  bool get isHindi => _locale.languageCode == 'hi';
  bool get isLoaded => _loaded;

  LocaleProvider() {
    load();
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_prefsKey);
      if (code == 'hi' || code == 'en') {
        _locale = Locale(code!);
      }
    } catch (_) {}
    currentAppLocale = _locale;
    _loaded = true;
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    final code = locale.languageCode == 'hi' ? 'hi' : 'en';
    if (_locale.languageCode == code) return;
    _locale = Locale(code);
    currentAppLocale = _locale;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, code);
    } catch (_) {}
  }
}
