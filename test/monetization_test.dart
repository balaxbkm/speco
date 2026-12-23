import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speco/core/storage/prefs.dart';
import 'package:speco/features/monetization/application/monetization_service.dart';
import 'package:speco/features/monetization/data/ads_gateway.dart';
import 'package:speco/features/monetization/data/store_gateway.dart';

class FakeAds implements AdsGateway {
  int starts = 0, shown = 0;
  bool available = true;
  @override
  Future<bool> start() async => ++starts > 0;
  @override
  void preloadInterstitial() {}
  @override
  Future<bool> showInterstitial() async {
    if (available) shown++;
    return available;
  }

  @override
  Future<bool> needsPrivacyOptions() async => false;
  @override
  Future<void> showPrivacyOptions() async {}
  @override
  void dispose() {}
}

class FakeStore implements StoreGateway {
  final out = StreamController<StoreEvent>.broadcast();
  StoreEvent? onRestore;
  bool online = true;
  @override
  Stream<StoreEvent> get events => out.stream;
  @override
  Future<String?> price() async => '₹99.00';
  @override
  Future<void> buy() async => online ? null : throw StateError('offline');
  @override
  Future<void> restore() async {
    if (!online) throw StateError('offline');
    if (onRestore != null) out.add(onRestore!);
  }
}

void main() {
  late FakeAds ads;
  late FakeStore store;

  Future<ProviderContainer> open([Map<String, Object>? saved]) async {
    if (saved != null) SharedPreferences.setMockInitialValues(saved);
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        adsGatewayProvider.overrideWithValue(ads),
        storeGatewayProvider.overrideWithValue(store),
      ],
    );
    addTearDown(c.dispose);
    c.listen(monetizationProvider, (_, _) {});
    return c;
  }

  setUp(() {
    ads = FakeAds();
    store = FakeStore();
  });

  Future<List<int>> exportSix(MonetizationService m) async => [
    for (var i = 1; i <= 6; i++)
      await () async {
        await m.recordExport();
        await m.maybeShowInterstitial();
        return ads.shown;
      }(),
  ];

  test('ads follow exports 2, 4 and 6, never the first', () async {
    final m = (await open({})).read(monetizationProvider.notifier);
    await m.startAds();
    expect(await exportSix(m), [0, 1, 1, 2, 2, 3]);
  });

  test('tapping Done again does not show a second ad', () async {
    final m = (await open({'ads.exports': 2}))
        .read(monetizationProvider.notifier);
    await m.startAds();
    await m.maybeShowInterstitial();
    await m.maybeShowInterstitial();
    expect(ads.shown, 1);
  });

  test('an ad that was not ready is not counted as shown', () async {
    final m = (await open({'ads.exports': 2}))
        .read(monetizationProvider.notifier);
    await m.startAds();
    ads.available = false;
    await m.maybeShowInterstitial();
    ads.available = true;
    await m.maybeShowInterstitial();
    expect(ads.shown, 1);
  });

  test('Pro never starts the ad SDK or shows an ad', () async {
    final m = (await open({'pro.owned': true}))
        .read(monetizationProvider.notifier);
    await m.startAds();
    await exportSix(m);
    expect((ads.starts, ads.shown), (0, 0));
  });

  test('a purchase hides ads now and after a restart with no store', () async {
    final c = await open({});
    final m = c.read(monetizationProvider.notifier);
    await m.startAds();
    expect(c.read(monetizationProvider).showAds, isTrue);
    store.out.add(StoreEvent.pending);
    await pumpEventQueue();
    expect(c.read(monetizationProvider).status, ProStatus.pending);
    expect(c.read(monetizationProvider).isPro, isFalse, reason: 'not paid yet');
    store.out.add(StoreEvent.owned);
    await pumpEventQueue();
    expect(c.read(monetizationProvider).showAds, isFalse);

    store = FakeStore()..online = false;
    expect((await open()).read(monetizationProvider).isPro, isTrue);
  });

  test('cancelling returns to free, and never removes Pro', () async {
    final c = await open({});
    store.out
      ..add(StoreEvent.pending)
      ..add(StoreEvent.canceled);
    await pumpEventQueue();
    expect(c.read(monetizationProvider).status, ProStatus.free);
    store.out
      ..add(StoreEvent.owned)
      ..add(StoreEvent.failed);
    await pumpEventQueue();
    expect(c.read(monetizationProvider).isPro, isTrue);
  });

  test('restore reports each outcome', () async {
    final c = await open({});
    final m = c.read(monetizationProvider.notifier);
    store.online = false;
    expect(await m.restore(), RestoreOutcome.storeUnavailable);
    store
      ..online = true
      ..onRestore = StoreEvent.restored;
    expect(await m.restore(), RestoreOutcome.restored);
    expect(c.read(monetizationProvider).isPro, isTrue);
  });
}
