import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/store.dart';
import 'l10n.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

class GymApp extends StatelessWidget {
  const GymApp({super.key, required this.store});

  final GymStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final s = S(store.lang);
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: s.appName,
          theme: buildLightTheme(),
          darkTheme: buildDarkTheme(),
          themeMode: store.themeMode,
          locale: Locale(store.lang.code),
          supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
          localizationsDelegates: const <LocalizationsDelegate<Object>>[
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) => Directionality(
            textDirection: store.lang.rtl ? TextDirection.rtl : TextDirection.ltr,
            child: child ?? const SizedBox.shrink(),
          ),
          home: HomeShell(store: store),
        );
      },
    );
  }
}
