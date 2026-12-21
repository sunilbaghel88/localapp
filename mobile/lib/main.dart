import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'app_router.dart';
import 'core/app_keys.dart';
import 'l10n/l10n.dart';
import 'providers/auth_provider.dart';
import 'providers/branding_provider.dart';
import 'providers/locale_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  GoRouter? _router;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => BrandingProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
      ],
      child: Builder(
        builder: (context) {
          _router ??= createRouter(context);
          return Consumer<LocaleProvider>(
            builder: (context, localeProvider, _) {
              return MaterialApp.router(
                scaffoldMessengerKey: rootScaffoldMessengerKey,
                onGenerateTitle: (context) => context.l10n.appTitle,
                locale: localeProvider.locale,
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                theme: ThemeData(
                  colorScheme: ColorScheme.fromSeed(
                    seedColor: Colors.amber,
                    brightness: Brightness.light,
                  ),
                  useMaterial3: true,
                ),
                routerConfig: _router!,
              );
            },
          );
        },
      ),
    );
  }
}
