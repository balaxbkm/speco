import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../core/config/ad_config.dart';

/// Everything the app needs from an ad network, so tests need no plugin.
abstract interface class AdsGateway {
  /// Asks for consent where the law requires it, then starts the SDK.
  /// Returns whether ads may be requested.
  Future<bool> start();
  void preloadInterstitial();

  /// Returns true only if an ad was actually shown. Completes when closed.
  Future<bool> showInterstitial();
  Future<bool> needsPrivacyOptions();
  Future<void> showPrivacyOptions();
  void dispose();
}

class GoogleAdsGateway implements AdsGateway {
  InterstitialAd? _ad;
  bool _loading = false, _started = false;

  @override
  Future<bool> start() async {
    if (_started) return true;
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
        if (!done.isCompleted) done.complete();
      },
      (_) {
        if (!done.isCompleted) done.complete();
      },
    );
    await done.future;
    if (!await ConsentInformation.instance.canRequestAds()) return false;
    await MobileAds.instance.initialize();
    return _started = true;
  }

  @override
  void preloadInterstitial() {
    if (!_started || _loading || _ad != null) return;
    _loading = true;
    InterstitialAd.load(
      adUnitId: AdConfig.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loading = false;
          _ad = ad;
        },
        onAdFailedToLoad: (e) {
          _loading = false;
          debugPrint('Interstitial not loaded: ${e.code}');
        },
      ),
    );
  }

  @override
  Future<bool> showInterstitial() async {
    final ad = _ad;
    if (ad == null) return false;
    _ad = null;
    final closed = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        closed.complete(true);
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        closed.complete(false);
      },
    );
    await ad.show();
    return closed.future;
  }

  @override
  Future<bool> needsPrivacyOptions() async =>
      await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
      PrivacyOptionsRequirementStatus.required;

  @override
  Future<void> showPrivacyOptions() =>
      ConsentForm.showPrivacyOptionsForm((_) {});

  @override
  void dispose() {
    _ad?.dispose();
    _ad = null;
  }
}
