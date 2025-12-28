import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter/foundation.dart';

/// Service to manage AdMob rewarded ads
class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  // AdMob Ad Unit IDs
  static const String _rewardedAdUnitId = 'ca-app-pub-9584634827262817/7623188117';
  
  // Test Ad Unit ID (use during development)
  static const String _testRewardedAdUnitId = 'ca-app-pub-3940256099942544/5224354917';
  
  RewardedAd? _rewardedAd;
  bool _isAdLoaded = false;
  bool _isInitialized = false;

  bool get isAdLoaded => _isAdLoaded;
  bool get isInitialized => _isInitialized;

  /// Get the appropriate ad unit ID (test in debug, real in release)
  String get _adUnitId {
    if (kDebugMode) {
      return _testRewardedAdUnitId; // Use test ads in debug mode
    }
    return _rewardedAdUnitId;
  }

  /// Initialize the Mobile Ads SDK
  Future<void> init() async {
    if (_isInitialized) return;
    
    try {
      await MobileAds.instance.initialize();
      _isInitialized = true;
      debugPrint('AdMob SDK initialized');
      
      // Preload first ad
      await loadRewardedAd();
    } catch (e) {
      debugPrint('Error initializing AdMob: $e');
    }
  }

  /// Load a rewarded ad
  Future<void> loadRewardedAd() async {
    if (!_isInitialized) {
      debugPrint('AdMob not initialized, cannot load ad');
      return;
    }

    await RewardedAd.load(
      adUnitId: _adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isAdLoaded = true;
          debugPrint('Rewarded ad loaded successfully');
        },
        onAdFailedToLoad: (error) {
          _isAdLoaded = false;
          _rewardedAd = null;
          debugPrint('Rewarded ad failed to load: ${error.message}');
        },
      ),
    );
  }

  /// Show a rewarded ad and return true if reward was earned
  Future<bool> showRewardedAd({
    required Function(AdWithoutView, RewardItem) onUserEarnedReward,
    Function()? onAdDismissed,
    Function(AdError)? onAdFailed,
  }) async {
    if (!_isAdLoaded || _rewardedAd == null) {
      debugPrint('Rewarded ad not ready');
      // Try to load for next time
      loadRewardedAd();
      return false;
    }

    bool rewardEarned = false;

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        debugPrint('Rewarded ad dismissed');
        ad.dispose();
        _rewardedAd = null;
        _isAdLoaded = false;
        
        // Preload next ad
        loadRewardedAd();
        
        onAdDismissed?.call();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('Rewarded ad failed to show: ${error.message}');
        ad.dispose();
        _rewardedAd = null;
        _isAdLoaded = false;
        
        // Preload next ad
        loadRewardedAd();
        
        onAdFailed?.call(error);
      },
    );

    await _rewardedAd!.show(
      onUserEarnedReward: (ad, reward) {
        debugPrint('User earned reward: ${reward.amount} ${reward.type}');
        rewardEarned = true;
        onUserEarnedReward(ad, reward);
      },
    );

    return rewardEarned;
  }

  /// Dispose of ads when no longer needed
  void dispose() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
    _isAdLoaded = false;
  }
}
