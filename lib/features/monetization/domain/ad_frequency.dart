import '../../../core/config/ad_config.dart';

/// Decides when a full-screen ad may follow an export.
///
/// Exports 2, 4, 6… qualify, each at most once. The caller only asks when the
/// user taps Done, so nobody sees an ad before their result.
class AdFrequency {
  const AdFrequency({this.exports = 0, this.lastShownAt = 0});
  final int exports, lastShownAt;

  bool get shouldShow =>
      exports - lastShownAt >= AdConfig.exportsPerInterstitial;

  AdFrequency exported() =>
      AdFrequency(exports: exports + 1, lastShownAt: lastShownAt);
  AdFrequency shown() => AdFrequency(exports: exports, lastShownAt: exports);
}
