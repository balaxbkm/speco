import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';

import '../../../core/config/ad_config.dart';

enum StoreEvent { pending, owned, restored, canceled, failed }

abstract interface class StoreGateway {
  Stream<StoreEvent> get events;

  /// The store's own localised price, or null if it cannot be reached.
  Future<String?> price();
  Future<void> buy();
  Future<void> restore();
}

class AppStoreGateway implements StoreGateway {
  final _iap = InAppPurchase.instance;
  ProductDetails? _product;

  @override
  late final Stream<StoreEvent> events = _iap.purchaseStream
      .asyncExpand((list) => Stream.fromIterable(list))
      .where((p) => p.productID == AdConfig.proProductId || p.error != null)
      .asyncMap((p) async {
        // Unfinished transactions are refunded by Google after three days.
        if (p.pendingCompletePurchase) await _iap.completePurchase(p);
        return switch (p.status) {
          PurchaseStatus.pending => StoreEvent.pending,
          PurchaseStatus.purchased => StoreEvent.owned,
          PurchaseStatus.restored => StoreEvent.restored,
          PurchaseStatus.canceled => StoreEvent.canceled,
          PurchaseStatus.error => StoreEvent.failed,
        };
      })
      .asBroadcastStream();

  @override
  Future<String?> price() async {
    if (!await _iap.isAvailable()) return null;
    final r = await _iap.queryProductDetails({AdConfig.proProductId});
    if (r.productDetails.isEmpty) return null;
    return (_product = r.productDetails.first).price;
  }

  @override
  Future<void> buy() async {
    if (_product == null) await price();
    final product = _product;
    if (product == null) throw StateError('store unavailable');
    await _iap.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: product),
    );
  }

  @override
  Future<void> restore() async {
    if (!await _iap.isAvailable()) throw StateError('store unavailable');
    await _iap.restorePurchases();
  }
}
