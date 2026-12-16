import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app/routes.dart';
import 'app/theme.dart';
import 'core/app_languages.dart';
import 'data/app_store.dart';
import 'l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent));
  await store.loadLanguage(); // apply the saved language before the first frame
  runApp(const RetailerApp());
}

class RetailerApp extends StatelessWidget {
  const RetailerApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuild the whole app when the language changes so every screen re-renders in the new locale.
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return MaterialApp(
          title: 'Prime Locker Pro',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          locale: store.locale,
          supportedLocales: [for (final l in kAppLanguages) l.locale],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          initialRoute: Routes.splash,
          onGenerateRoute: onGenerateRoute,
        );
      },
    );
  }
}
