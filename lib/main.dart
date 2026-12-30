import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/home_shell_screen.dart';
import 'screens/preload_splash_screen.dart';
import 'services/market_engine.dart';
import 'theme/accu_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AccuColors.bgSurface,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const AccuGoldApp());
}

class AccuGoldApp extends StatefulWidget {
  const AccuGoldApp({super.key});

  @override
  State<AccuGoldApp> createState() => _AccuGoldAppState();
}

class _AccuGoldAppState extends State<AccuGoldApp> {
  late final MarketEngine _engine;
  bool _preloadComplete = false;

  @override
  void initState() {
    super.initState();
    _engine = MarketEngine();
  }

  @override
  void dispose() {
    _engine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AccuGold مصر',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'EG'),
      supportedLocales: const [
        Locale('ar', 'EG'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AccuColors.bgDeep,
        colorScheme: const ColorScheme.dark(
          primary: AccuColors.goldPrimary,
          secondary: AccuColors.emeraldBright,
          surface: AccuColors.bgSurface,
        ),
      ),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 600),
        switchInCurve: Curves.easeOutCubic,
        child: _preloadComplete
            ? HomeShellScreen(
                key: const ValueKey('home_shell'),
                engine: _engine,
              )
            : PreloadSplashScreen(
                key: const ValueKey('preload_splash'),
                engine: _engine,
                onFinished: () {
                  setState(() => _preloadComplete = true);
                },
              ),
      ),
    );
  }
}
