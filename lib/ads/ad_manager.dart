import 'dart:async';

import 'package:flutter/material.dart';

import '../core/audio_manager.dart';
import '../core/app_colors.dart';
import '../core/constants.dart';
import '../core/fonts.dart';
import '../poki/poki_sdk.dart';

/// Outcome of a rewarded-ad request.
enum RewardResult {
  /// The user watched to the end: grant the reward.
  rewarded,

  /// The ad showed but was closed early: no reward.
  dismissed,

  /// No ad could be shown (no fill, offline): no reward.
  unavailable,
}

/// Poki ad orchestrator — drop-in replacement for the former
/// AdMob/Unity `AdManager` with the same public API the screens already use.
///
///  * Interstitials map to `PokiSDK.commercialBreak()` and keep the original
///    pacing (never before [AppConstants.interstitialFirstLevel], session
///    grace, level gap + time gap since any full-screen ad).
///  * Rewarded ads map to `PokiSDK.rewardedBreak()`; a reward is granted only
///    when the SDK resolves `true`.
///  * No third-party ad SDKs, consent SDKs, or network calls of our own —
///    Poki blocks all external requests and rejects mobile ad SDKs.
class AdManager {
  // ── Pacing ───────────────────────────────────────────────────────────────────
  final DateTime _sessionStart = DateTime.now();
  DateTime? _lastFullscreenClosedAt;
  int _levelsSinceLastInterstitial = 0;
  bool _showingFullscreen = false;

  /// True while any full-screen ad is on screen.
  bool get isShowingFullscreen => _showingFullscreen;

  /// True for a few seconds after a full-screen ad closes. The game uses this
  /// to avoid treating "returned from ad" as "returned from background".
  bool get justClosedFullscreen {
    final t = _lastFullscreenClosedAt;
    return t != null && DateTime.now().difference(t).inSeconds < 3;
  }

  /// Whether Poki ads are switched on (controls showing ad buttons).
  /// Poki is always available on web; off-web there is no SDK.
  bool get adsEnabled => AppConstants.enablePokiAds;

  // ── Initialization ────────────────────────────────────────────────────────────

  /// Poki initialisation happens in `main.dart` (before the first frame).
  /// Kept for API compatibility; safe to call more than once.
  Future<void> initialize() async {
    await PokiSdk.init();
  }

  /// Poki has no UMP-style privacy options form.
  Future<bool> isPrivacyOptionsRequired() async => false;

  /// No-op (kept for API compatibility).
  Future<void> showPrivacyOptions() async {}

  void _onFullscreenOpened() => _showingFullscreen = true;

  void _onFullscreenClosed() {
    _showingFullscreen = false;
    _lastFullscreenClosedAt = DateTime.now();
  }

  /// Poki requires game audio to mute during ad playback. Duck the music
  /// (remembering the player's own setting) and restore it afterwards.
  bool _duckedMusic = false;

  void _duckAudioForAd() {
    final audio = AudioManager.instance;
    if (audio.musicEnabled) {
      _duckedMusic = true;
      audio.setMusicEnabled(false);
    }
  }

  void _restoreAudioAfterAd() {
    if (_duckedMusic) {
      _duckedMusic = false;
      AudioManager.instance.setMusicEnabled(true);
    }
  }

  // ── Interstitial pacing ───────────────────────────────────────────────────────

  /// Counts a finished level towards the next interstitial. Never shows one.
  void onLevelComplete(int levelNumber) {
    _levelsSinceLastInterstitial++;
  }

  bool _interstitialAllowed(int levelNumber) {
    if (levelNumber < AppConstants.interstitialFirstLevel) return false;
    if (_levelsSinceLastInterstitial < AppConstants.interstitialEveryNLevels) {
      return false;
    }
    final now = DateTime.now();
    if (now.difference(_sessionStart).inSeconds <
        AppConstants.interstitialSessionGraceSeconds) {
      return false;
    }
    final last = _lastFullscreenClosedAt;
    if (last != null &&
        now.difference(last).inSeconds <
            AppConstants.interstitialMinSecondsBetween) {
      return false;
    }
    return true;
  }

  /// Shows a Poki commercial break at a natural break if pacing allows.
  /// Completes once the ad is closed (or immediately if none is shown).
  Future<void> maybeShowInterstitial({required int levelNumber}) async {
    if (_showingFullscreen || !adsEnabled) return;
    if (!_interstitialAllowed(levelNumber)) return;
    _onFullscreenOpened();
    _duckAudioForAd();
    _levelsSinceLastInterstitial = 0;
    try {
      await PokiSdk.commercialBreak();
    } finally {
      _restoreAudioAfterAd();
      _onFullscreenClosed();
    }
  }

  // ── Rewarded ──────────────────────────────────────────────────────────────────

  /// Shows a Poki rewarded break. [onShown] fires when the ad appears.
  Future<RewardResult> showRewarded({VoidCallback? onShown}) async {
    if (_showingFullscreen || !adsEnabled) return RewardResult.unavailable;
    _onFullscreenOpened();
    _duckAudioForAd();
    onShown?.call();
    try {
      final earned = await PokiSdk.rewardedBreak();
      return earned ? RewardResult.rewarded : RewardResult.dismissed;
    } catch (_) {
      return RewardResult.unavailable;
    } finally {
      _restoreAudioAfterAd();
      _onFullscreenClosed();
    }
  }

  /// Shows a small "Loading ad…" overlay while the rewarded break starts,
  /// then the ad. Shows a snackbar when nothing is available or it was
  /// closed early. Returns the [RewardResult].
  Future<RewardResult> showRewardedWithLoader(BuildContext context) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    bool loaderOpen = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (_) => const PopScope(canPop: false, child: _AdLoader()),
    );

    void closeLoader() {
      if (loaderOpen) {
        loaderOpen = false;
        navigator.pop();
      }
    }

    final result = await showRewarded(onShown: closeLoader);
    closeLoader();

    if (result != RewardResult.rewarded && messenger != null) {
      messenger
        ..clearSnackBars()
        ..showSnackBar(SnackBar(
          content: Text(
            result == RewardResult.unavailable
                ? 'No video available right now. Please try again in a moment.'
                : 'Video closed early — no reward this time.',
            style: AppFonts.quicksand(
                fontWeight: FontWeight.w800, color: Colors.white),
          ),
          backgroundColor: const Color(0xFFC0392B),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 2),
        ));
    }
    return result;
  }

  void dispose() {}
}

class _AdLoader extends StatelessWidget {
  const _AdLoader();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.surfaceLight, width: 2),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3), blurRadius: 24),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: CircularProgressIndicator(
                  strokeWidth: 3.5,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Loading Ad...',
                style: AppFonts.quicksand(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
