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

  Future<void> showRewardedAd({
    required Function(dynamic, dynamic) onUserEarnedReward,
    Function()? onAdDismissed,
    Function(dynamic)? onAdFailed,
  }) async {
    debugPrint('AdService: showRewardedAd - Ads disabled');
    // Simulate reward for testing
    onUserEarnedReward(null, null);
  }

  void dispose() {
    debugPrint('AdService: dispose');
  }
}
