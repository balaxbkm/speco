import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/ad_config.dart';
import '../../../core/theme/speco_theme.dart';
import '../../../core/utils/format.dart';
import '../application/monetization_service.dart';

/// Anchored banner. Used on Home and the preset list, and nowhere else.
///
/// Its space is reserved before the ad loads, so nothing moves under a
/// finger. It takes no space for Pro users, or if no ad is available.
class AdSlot extends ConsumerWidget {
  const AdSlot({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final show = ref.watch(monetizationProvider.select((m) => m.showAds));
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    if (!show || typing) {
      return SizedBox(
        height: typing ? 0 : MediaQuery.paddingOf(context).bottom,
      );
    }
    return LayoutBuilder(
      builder: (context, box) => _Banner(
        key: ValueKey(box.maxWidth.truncate()),
        width: box.maxWidth.truncate(),
      ),
    );
  }
}

class _Banner extends StatefulWidget {
  const _Banner({super.key, required this.width});
  final int width;
  @override
  State<_Banner> createState() => _BannerState();
}

class _BannerState extends State<_Banner> {
  BannerAd? _ad;
  double _height = 60;
  bool _loaded = false, _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      // The larger replacement can cover a fifth of a small phone.
      // ignore: deprecated_member_use
      final size =
          // ignore: deprecated_member_use
          await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
            widget.width,
          );
      if (!mounted) return;
      if (size == null) return setState(() => _failed = true);
      setState(() => _height = size.height.toDouble());
      final ad = BannerAd(
        adUnitId: AdConfig.banner,
        size: size,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (_) {
            if (mounted) setState(() => _loaded = true);
          },
          onAdFailedToLoad: (ad, _) {
            ad.dispose();
            _ad = null;
            if (mounted) setState(() => _failed = !_loaded);
          },
        ),
      );
      _ad = ad;
      await ad.load();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return SizedBox(height: MediaQuery.paddingOf(context).bottom);
    }
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bar,
        border: Border(top: BorderSide(color: c.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          // Space between app controls and the ad prevents wrong taps.
          padding: const EdgeInsets.only(top: 8),
          child: SizedBox(
            height: _height,
            width: double.infinity,
            child: _loaded && _ad != null
                ? AdWidget(ad: _ad!)
                : Center(
                    child: Text(
                      context.l10n.ad,
                      style: SpecoText.small.copyWith(color: c.inkMuted),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
