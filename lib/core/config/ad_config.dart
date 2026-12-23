import 'dart:io';

/// The only place ad and product IDs live.
///
/// These are Google's public test units. Before release, pass real IDs with
/// `--dart-define-from-file=config/prod.json` and set the AdMob app ID in
/// `android/key.properties` and `ios/Flutter/Admob.xcconfig`. See
/// `docs/release.md`.
abstract final class AdConfig {
  static const _androidBanner = String.fromEnvironment(
    'ANDROID_BANNER_ID',
    defaultValue: 'ca-app-pub-3940256099942544/9214589741',
  );
  static const _androidInterstitial = String.fromEnvironment(
    'ANDROID_INTERSTITIAL_ID',
    defaultValue: 'ca-app-pub-3940256099942544/1033173712',
  );
  static const _iosBanner = String.fromEnvironment(
    'IOS_BANNER_ID',
    defaultValue: 'ca-app-pub-3940256099942544/2435281174',
  );
  static const _iosInterstitial = String.fromEnvironment(
    'IOS_INTERSTITIAL_ID',
    defaultValue: 'ca-app-pub-3940256099942544/4411468910',
  );

  static String get banner => Platform.isIOS ? _iosBanner : _androidBanner;
  static String get interstitial =>
      Platform.isIOS ? _iosInterstitial : _androidInterstitial;

  /// One-time purchase that removes ads and unlocks unlimited presets.
  static const proProductId = 'remove_ads_pro';

  /// At most one full-screen ad per this many exports, never on the first.
  static const exportsPerInterstitial = 2;

  static const freePresetLimit = 3;
}
