import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'language_provider.dart';
import 'alert_state.dart';
import 'history_state.dart';
import 'soil_health_state.dart';
import 'splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFF1C1C1E),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<LanguageProvider>(
          create: (_) => LanguageProvider()..loadLanguage(),
        ),
        ChangeNotifierProvider<AlertState>(
          create: (_) => AlertState(),
        ),
        ChangeNotifierProvider<HistoryState>(
          create: (_) => HistoryState(),
        ),
        // SoilHealthState replaces TestingState as the single source of truth
        ChangeNotifierProvider<SoilHealthState>(
          create: (_) => SoilHealthState(),
        ),
      ],
      child: Consumer<LanguageProvider>(
        builder: (context, languageProvider, child) {
          return MaterialApp(
            title: 'Kisan Saathi',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF2D5F4C),
                primary: const Color(0xFF2D5F4C),
                secondary: const Color(0xFFB8956A),
                surface: const Color(0xFFF5F1EB),
              ),
              scaffoldBackgroundColor: const Color(0xFFF5F1EB),
              fontFamily: 'Inter',
              pageTransitionsTheme: const PageTransitionsTheme(
                builders: {
                  TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
                  TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
                },
              ),
              snackBarTheme: SnackBarThemeData(
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              splashFactory: InkSparkle.splashFactory,
            ),
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}