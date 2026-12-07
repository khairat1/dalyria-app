import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/dalyria_splash.dart';
import 'app/router.dart';
import 'core/config/env.dart';
import 'core/settings/app_settings.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    Env.validate();
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabasePublishableKey,
    );
    // Must be called exactly once, before any other Google sign-in call.
    await GoogleSignIn.instance.initialize(serverClientId: Env.googleWebClientId);
    await appSettings.load();
  } catch (e) {
    // Show the problem on screen instead of a blank screen / crash.
    runApp(ConfigErrorApp(message: '$e'));
    return;
  }

  runApp(const ProviderScope(child: DalyriaApp()));
}

class DalyriaApp extends StatelessWidget {
  const DalyriaApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuilds when the person picks a language on the Account tab.
    return ValueListenableBuilder<Locale?>(
      valueListenable: appSettings.locale,
      builder: (context, locale, child) => MaterialApp.router(
        onGenerateTitle: (context) => AppLocalizations.of(context).appName,
        theme: AppTheme.light(),
        locale: locale,
        // Our texts + the standard Material and Widgets texts.
        // GlobalMaterialLocalizations comes from material_ui, because the
        // generated list uses the old Flutter one that material_ui can't see.
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        // Arabic first: it is the fallback for any other phone language.
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: appRouter,
        // The launch animation covers the first screen on a cold start.
        builder: (context, child) =>
            DalyriaSplash(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}

/// Shown when the .env values are missing or incomplete.
class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Configuration problem:\n\n$message\n\n'
              'Fill in .env (copy .env.example), then stop the app and run:\n'
              'flutter run --dart-define-from-file=.env',
            ),
          ),
        ),
      ),
    );
  }
}