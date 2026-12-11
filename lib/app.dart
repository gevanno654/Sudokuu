import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'features/splash/splash_screen.dart';
import 'state/app_state.dart';

class SudokuuApp extends StatelessWidget {
  const SudokuuApp({super.key, required this.appState, this.home});

  final AppState appState;
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: appState,
      child: Consumer<AppState>(
        builder: (context, state, _) {
          return MaterialApp(
            title: 'Sudokuu',
            debugShowCheckedModeBanner: false,
            locale: const Locale('id'),
            supportedLocales: const [Locale('id')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: state.settings.darkMode
                ? ThemeMode.dark
                : ThemeMode.light,
            home: home ?? const SplashScreen(),
          );
        },
      ),
    );
  }
}
