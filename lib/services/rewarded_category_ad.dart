import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Rewarded unit from AdMob (category browse gate).
const String kCategoryRewardedAdUnitId =
    'ca-app-pub-3422720384917984/6532628680';

bool _categoryRewardedAdsSupported() {
  return !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
}

/// Starts loading the next rewarded ad in the background if none is ready.
/// Call after [MobileAds.instance.initialize] so the first user tap can reuse a warm ad.
void preloadCategoryRewardedAd() {
  if (!_categoryRewardedAdsSupported()) return;
  _CategoryRewardedAdHolder.instance._ensurePreload();
}

/// Shows a rewarded ad first, then runs [onContinue].
/// If ads are unavailable (unsupported platform, load/show failure), [onContinue] runs without an ad.
void showRewardedAdThenContinue(VoidCallback onContinue) {
  if (!_categoryRewardedAdsSupported()) {
    onContinue();
    return;
  }
  _CategoryRewardedAdHolder.instance._showThenContinue(onContinue);
}

class _CategoryRewardedAdHolder {
  _CategoryRewardedAdHolder._();
  static final _CategoryRewardedAdHolder instance = _CategoryRewardedAdHolder._();

  RewardedAd? _ready;
  Future<void>? _preloadFuture;

  Future<RewardedAd?> _loadRewardedAd() {
    final completer = Completer<RewardedAd?>();
    RewardedAd.load(
      adUnitId: kCategoryRewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          if (!completer.isCompleted) completer.complete(ad);
        },
        onAdFailedToLoad: (LoadAdError error) {
          if (kDebugMode) {
            debugPrint('Rewarded ad failed to load: $error');
          }
          if (!completer.isCompleted) completer.complete(null);
        },
      ),
    );
    return completer.future;
  }

  void _ensurePreload() {
    if (!_categoryRewardedAdsSupported()) return;
    if (_ready != null || _preloadFuture != null) return;
    _preloadFuture = _runPreload();
  }

  Future<void> _runPreload() async {
    try {
      final ad = await _loadRewardedAd();
      if (ad != null && _ready == null) {
        _ready = ad;
      } else {
        ad?.dispose();
      }
      if (_ready == null && _categoryRewardedAdsSupported()) {
        await Future<void>.delayed(const Duration(seconds: 4));
      }
    } finally {
      _preloadFuture = null;
    }
    if (_categoryRewardedAdsSupported() && _ready == null) {
      _ensurePreload();
    }
  }

  void _showThenContinue(VoidCallback onContinue) {
    var didContinue = false;
    void safeContinue() {
      if (didContinue) return;
      didContinue = true;
      onContinue();
    }

    void attachAndShow(RewardedAd ad) {
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (RewardedAd a) {
          a.dispose();
          safeContinue();
          _ensurePreload();
        },
        onAdFailedToShowFullScreenContent: (RewardedAd a, AdError error) {
          a.dispose();
          if (kDebugMode) {
            debugPrint('Rewarded ad failed to show: $error');
          }
          safeContinue();
          _ensurePreload();
        },
      );
      ad.show(
        onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
          if (kDebugMode) {
            debugPrint('Rewarded earned: ${reward.amount} ${reward.type}');
          }
        },
      );
    }

    unawaited((() async {
      RewardedAd? ad = _ready;
      if (ad != null) {
        _ready = null;
        attachAndShow(ad);
        _ensurePreload();
        return;
      }

      for (var i = 0; i < 40 && _ready == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }

      ad = _ready;
      if (ad != null) {
        _ready = null;
        attachAndShow(ad);
        _ensurePreload();
        return;
      }

      ad = await _loadRewardedAd();
      if (ad == null) {
        safeContinue();
        _ensurePreload();
        return;
      }
      attachAndShow(ad);
      _ensurePreload();
    })());
  }
}
