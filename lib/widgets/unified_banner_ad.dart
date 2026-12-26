import 'package:flutter/material.dart';

/// Banner placeholder for Poki.
///
/// Poki does not allow in-game banner ads — monetisation is via
/// `commercialBreak()` / `rewardedBreak()` only. This widget keeps the
/// original constructor so existing layout code compiles unchanged, and
/// renders nothing (the former reserved banner height is removed, which
/// also gives the board more room inside the 16:9 Poki canvas).
class UnifiedBannerAd extends StatelessWidget {
  const UnifiedBannerAd({super.key, this.admobUnitId, this.unityPlacementId});

  /// Kept for source compatibility; ignored on Poki.
  final String? admobUnitId;

  /// Kept for source compatibility; ignored on Poki.
  final String? unityPlacementId;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
