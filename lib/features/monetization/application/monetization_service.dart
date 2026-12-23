import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/prefs.dart';
import '../data/ads_gateway.dart';
import '../data/store_gateway.dart';
import '../domain/ad_frequency.dart';

final adsGatewayProvider = Provider<AdsGateway>((ref) {
  final g = GoogleAdsGateway();
  ref.onDispose(g.dispose);
  return g;
});
final storeGatewayProvider = Provider<StoreGateway>((ref) => AppStoreGateway());

enum ProStatus { free, pending, owned }

enum RestoreOutcome { restored, nothing, storeUnavailable }

class MonetizationState {
  const MonetizationState({
    required this.status,
    this.price,
    this.adsReady = false,
    this.privacyOptions = false,
    this.purchaseFailed = false,
  });
  final ProStatus status;
  final String? price;
  final bool adsReady, privacyOptions, purchaseFailed;

  bool get isPro => status == ProStatus.owned;
  bool get showAds => !isPro && adsReady;

  MonetizationState copyWith({
    ProStatus? status,
    String? price,
    bool? adsReady,
    bool? privacyOptions,
    bool? purchaseFailed,
  }) => MonetizationState(
    status: status ?? this.status,
    price: price ?? this.price,
    adsReady: adsReady ?? this.adsReady,
    privacyOptions: privacyOptions ?? this.privacyOptions,
    purchaseFailed: purchaseFailed ?? false,
  );
}

final monetizationProvider =
    NotifierProvider<MonetizationService, MonetizationState>(
      MonetizationService.new,
    );

/// Ads and the one-time Pro unlock. Screens only read [MonetizationState].
class MonetizationService extends Notifier<MonetizationState> {
  static const _proKey = 'pro.owned';
  static const _exportsKey = 'ads.exports';
  static const _shownKey = 'ads.lastShownAt';

  @override
  MonetizationState build() {
    final sub = ref
        .watch(storeGatewayProvider)
        .events
        .listen(_onStoreEvent, onError: (Object _) {});
    ref.onDispose(sub.cancel);
    // Read from the phone, so Pro works with no connection.
    final owned = ref.watch(prefsProvider).getBool(_proKey) ?? false;
    return MonetizationState(status: owned ? ProStatus.owned : ProStatus.free);
  }

  AdFrequency get _frequency {
    final p = ref.read(prefsProvider);
    return AdFrequency(
      exports: p.getInt(_exportsKey) ?? 0,
      lastShownAt: p.getInt(_shownKey) ?? 0,
    );
  }

  /// Pro users never start the ad SDK, so it makes no requests for them.
  Future<void> startAds() async {
    if (state.isPro) return;
    try {
      final ads = ref.read(adsGatewayProvider);
      final ready = await ads.start();
      final options = await ads.needsPrivacyOptions();
      if (!ref.mounted) return;
      state = state.copyWith(adsReady: ready, privacyOptions: options);
      if (ready && !state.isPro) ads.preloadInterstitial();
    } catch (_) {
      // No connection or no ad services: the app works the same without ads.
    }
  }

  Future<void> loadPrice() async {
    try {
      final price = await ref.read(storeGatewayProvider).price();
      if (ref.mounted && price != null) state = state.copyWith(price: price);
    } catch (_) {}
  }

  /// Call once per finished file, after the first successful save or share.
  Future<void> recordExport() async {
    final f = _frequency.exported();
    await ref.read(prefsProvider).setInt(_exportsKey, f.exports);
    if (!state.isPro) ref.read(adsGatewayProvider).preloadInterstitial();
  }

  /// Call only when the user leaves the result screen with Done.
  Future<void> maybeShowInterstitial() async {
    if (!state.showAds) return;
    final f = _frequency;
    if (!f.shouldShow) return;
    try {
      final ads = ref.read(adsGatewayProvider);
      if (await ads.showInterstitial()) {
        await ref.read(prefsProvider).setInt(_shownKey, f.shown().lastShownAt);
      }
      ads.preloadInterstitial();
    } catch (_) {}
  }

  /// Returns false if the store cannot be reached.
  Future<bool> buy() async {
    try {
      await ref.read(storeGatewayProvider).buy();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<RestoreOutcome> restore() async {
    final store = ref.read(storeGatewayProvider);
    try {
      final found = store.events
          .firstWhere((e) => e == StoreEvent.restored || e == StoreEvent.owned)
          .then((_) => true)
          .timeout(const Duration(seconds: 6), onTimeout: () => false);
      await store.restore();
      return await found ? RestoreOutcome.restored : RestoreOutcome.nothing;
    } catch (_) {
      return RestoreOutcome.storeUnavailable;
    }
  }

  Future<void> showPrivacyOptions() =>
      ref.read(adsGatewayProvider).showPrivacyOptions();

  void _onStoreEvent(StoreEvent e) {
    switch (e) {
      case StoreEvent.owned || StoreEvent.restored:
        ref.read(prefsProvider).setBool(_proKey, true);
        state = state.copyWith(status: ProStatus.owned);
      case StoreEvent.pending when !state.isPro:
        state = state.copyWith(status: ProStatus.pending);
      case StoreEvent.canceled || StoreEvent.failed when !state.isPro:
        state = state.copyWith(
          status: ProStatus.free,
          purchaseFailed: e == StoreEvent.failed,
        );
      default:
    }
  }
}
