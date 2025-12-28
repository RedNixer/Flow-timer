import 'package:flutter/foundation.dart';

/// Stub AdService - Google Mobile Ads disabled for iOS build
/// Re-enable by uncommenting google_mobile_ads in pubspec.yaml
class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  bool _isInitialized = false;
  
  bool get isInitialized => _isInitialized;
  bool get hasRewardedAdAvailable => false;

  Future<void> init() async {
    debugPrint('AdService: Ads disabled for this build');
    _isInitialized = true;
  }

  Future<void> loadRewardedAd() async {
    debugPrint('AdService: loadRewardedAd - Ads disabled');
  }

  /// Returns true if ad was shown successfully (or simulated), false otherwise
  Future<bool> showRewardedAd({
    required Function(dynamic, dynamic) onUserEarnedReward,
    Function()? onAdDismissed,
    Function(dynamic)? onAdFailed,
  }) async {
    debugPrint('AdService: showRewardedAd - Ads disabled, simulating reward');
    // Simulate reward for testing - always give reward when ads are disabled
    onUserEarnedReward(null, null);
    if (onAdDismissed != null) {
      onAdDismissed();
    }
    return true; // Return true to indicate success
  }

  void dispose() {
    debugPrint('AdService: dispose');
  }
}
