import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/repositories/progress_repository.dart';
import 'data/repositories/level_repository.dart';
import 'ads/ad_manager.dart';
import 'core/audio_manager.dart';
import 'poki/poki_sdk.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 0. Local error logging only — no Firebase/Crashlytics on Poki
  //    (external network requests are blocked and rejected).
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('Flutter framework error: ${details.exception}');
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Async platform error: $error');
    return true;
  };

  // 0b. Poki SDK — must finish init before gameplay starts.
  try {
    await PokiSdk.init();
  } catch (e) {
    debugPrint('Poki init error (continuing): $e');
  }

  // 1. Initialize AudioManager safely
  try {
    await AudioManager.instance.initialize();
  } catch (e) {
    debugPrint('AudioManager init error: $e');
  }

  // 2. Lock to portrait safely (web: no-op, guarded).
  try {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
  } catch (e) {
    debugPrint('Orientations init error: $e');
  }

  // 3. Edge-to-edge system UI safely
  try {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
      systemNavigationBarDividerColor: Colors.transparent,
    ));
  } catch (e) {
    debugPrint('System UI init error: $e');
  }

  // 4. Init SharedPreferences & Repositories safely.
  //    On web this uses localStorage; in Incognito/blocked-storage contexts
  //    getInstance() can throw — fall back to in-memory defaults (null prefs)
  //    so the game still runs for the session.
  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (e) {
    debugPrint('SharedPreferences init error (in-memory fallback): $e');
    prefs = null;
  }

  final progressRepo = ProgressRepository(prefs);
  final levelRepo = LevelRepository(prefs);

  try {
    await levelRepo.loadPregeneratedLevels();
  } catch (e) {
    debugPrint('LevelRepository init error: $e');
  }

  // 5. AdManager is backed by the Poki SDK (commercial/rewarded breaks).
  final adManager = AdManager();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => progressRepo),
        Provider<LevelRepository>(create: (_) => levelRepo),
        Provider<AdManager>(create: (_) => adManager),
      ],
      child: const ArrowPuzzleApp(),
    ),
  );

  // Loading is complete once the first frame is up.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    PokiSdk.gameLoadingFinished();
  });
}
