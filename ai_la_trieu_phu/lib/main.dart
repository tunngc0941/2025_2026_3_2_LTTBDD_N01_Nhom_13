import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:ai_la_trieu_phu/l10n/app_localizations.dart';

import 'providers/game_provider.dart';
import 'providers/language_provider.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => LanguageProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => GameProvider(),
        ),
      ],
      child: Consumer<LanguageProvider>(
        builder: (context, lang, _) {
          return MaterialApp(
            title: 'Ai Là Triệu Phú',
            debugShowCheckedModeBanner: false,
            locale: Locale(lang.langCode),
            localizationsDelegates:
                AppLocalizations.localizationsDelegates,
            supportedLocales:
                AppLocalizations.supportedLocales,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFFFFD700),
                brightness: Brightness.dark,
              ),
              fontFamily: 'Roboto',
              useMaterial3: true,
            ),
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
