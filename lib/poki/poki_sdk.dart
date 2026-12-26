import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';

/// Dart JS-interop wrapper for the Poki HTML5 SDK (v2).
///
/// The SDK script (`https://game-cdn.poki.com/scripts/v2/poki-sdk.js`) is
/// loaded by `web/index.html`. Every call is guarded with try/catch so the
/// game keeps running when the SDK is absent (local dev without the CDN,
/// offline, or Poki Inspector blocking network access).
///
/// API verified against the live v2 script:
///  * `PokiSDK.init()` -> Promise<void>
///  * `PokiSDK.commercialBreak()` -> Promise<void>
///  * `PokiSDK.rewardedBreak()` -> Promise<boolean> (true = reward earned)
///  * `gameLoadingFinished`, `gameplayStart`, `gameplayStop` -> fire-and-forget
@JS('PokiSDK')
external _PokiSdkJS? get _poki;

extension type _PokiSdkJS._(JSObject _) implements JSObject {
  external JSPromise<JSAny?> init();
  external void gameLoadingFinished();
  external void gameplayStart();
  external void gameplayStop();
  external JSPromise<JSAny?> commercialBreak();
  external JSPromise<JSBoolean> rewardedBreak();
}

class PokiSdk {
  PokiSdk._();

  static bool _initialized = false;
  static bool _loadingFinished = false;
  static bool _inGameplay = false;

  static bool get isInitialized => _initialized;

  /// Initialises the SDK. Never throws and never blocks startup for long:
  /// outside Poki's domain the init promise may stay pending (its
  /// ad-settings fetch fails), so callers race it against a short timeout
  /// and continue — the SDK queues calls until it is ready on Poki itself.
  static Future<void> init() async {
    if (_initialized) return;
    final sdk = _poki;
    if (sdk == null) {
      debugPrint('[Poki] SDK not found — running without Poki (local dev).');
      return;
    }
    try {
      await sdk.init().toDart.timeout(
        const Duration(seconds: 3),
        onTimeout: () {
          debugPrint('[Poki] init() timed out (continuing; SDK queues calls).');
          return null;
        },
      );
      _initialized = true;
      debugPrint('[Poki] init() done.');
    } catch (e) {
      debugPrint('[Poki] init() failed (continuing): $e');
    }
  }

  /// Call once loading is complete. Never throws.
  static void gameLoadingFinished() {
    if (_loadingFinished) return;
    _loadingFinished = true;
    try {
      _poki?.gameLoadingFinished();
      debugPrint('[Poki] gameLoadingFinished()');
    } catch (e) {
      debugPrint('[Poki] gameLoadingFinished() failed (ignored): $e');
    }
  }

  /// Call when active gameplay starts. Never throws.
  static void gameplayStart() {
    if (_inGameplay) return;
    _inGameplay = true;
    try {
      _poki?.gameplayStart();
      debugPrint('[Poki] gameplayStart()');
    } catch (e) {
      debugPrint('[Poki] gameplayStart() failed (ignored): $e');
    }
  }

  /// Call when active gameplay ends (menus, level complete, game over,
  /// backgrounded). Never throws.
  static void gameplayStop() {
    if (!_inGameplay) return;
    _inGameplay = false;
    try {
      _poki?.gameplayStop();
      debugPrint('[Poki] gameplayStop()');
    } catch (e) {
      debugPrint('[Poki] gameplayStop() failed (ignored): $e');
    }
  }

  /// Interstitial ad break. Resolves when the break ends; never throws.
  static Future<void> commercialBreak() async {
    final sdk = _poki;
    if (sdk == null) return;
    try {
      await sdk.commercialBreak().toDart;
      debugPrint('[Poki] commercialBreak() done.');
    } catch (e) {
      debugPrint('[Poki] commercialBreak() failed (ignored): $e');
    }
  }

  /// Rewarded ad break. Returns true only when the user watched to the end
  /// and earned the reward. Never throws (returns false on any failure).
  static Future<bool> rewardedBreak() async {
    final sdk = _poki;
    if (sdk == null) return false;
    try {
      final earned = await sdk.rewardedBreak().toDart;
      debugPrint('[Poki] rewardedBreak() -> $earned');
      return earned.toDart;
    } catch (e) {
      debugPrint('[Poki] rewardedBreak() failed (no reward): $e');
      return false;
    }
  }
}
