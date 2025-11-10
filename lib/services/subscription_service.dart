import 'dart:async';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class SubscriptionInitialization {
  const SubscriptionInitialization({
    required this.available,
    required this.products,
  });

  final bool available;
  final List<ProductDetails> products;
}

class SubscriptionStatus {
  const SubscriptionStatus({
    required this.isActive,
    this.planId,
    this.expiresAt,
  });

  final bool isActive;
  final String? planId;
  final DateTime? expiresAt;

  bool get isExpired =>
      isActive && expiresAt != null && DateTime.now().isAfter(expiresAt!);

  SubscriptionStatus normalize() =>
      isExpired ? const SubscriptionStatus(isActive: false) : this;

  static const empty = SubscriptionStatus(isActive: false);
}

class SubscriptionService {
  SubscriptionService();

  static const subscriptionBoxName = 'subscription';
  static const _statusKey = 'isSubscribed';
  static const _planKey = 'planId';
  static const _expiryKey = 'expiresAt';

  static const Set<String> _productIds = {
    'weekly_nfl',
    'monthly_nfl',
    'yearly_plannfl',
  };

  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _purchaseUpdatesSubscription;

  Future<SubscriptionInitialization> initialize(
    void Function(List<PurchaseDetails>) onPurchaseUpdate,
  ) async {
    final available = await _inAppPurchase.isAvailable();
    List<ProductDetails> products = [];

    if (available) {
      _purchaseUpdatesSubscription?.cancel();
      _purchaseUpdatesSubscription = _inAppPurchase.purchaseStream.listen(
        onPurchaseUpdate,
        onDone: () => _purchaseUpdatesSubscription?.cancel(),
        onError: (_) {},
      );

      final response = await _inAppPurchase.queryProductDetails(_productIds);
      if (response.error == null) {
        products = response.productDetails;
      }
    }

    return SubscriptionInitialization(available: available, products: products);
  }

  Future<bool> purchase(ProductDetails product) async {
    final purchaseParam = PurchaseParam(productDetails: product);
    return _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
  }

  Future<void> restorePurchases() => _inAppPurchase.restorePurchases();

  Future<void> completePurchase(PurchaseDetails details) async {
    if (details.pendingCompletePurchase) {
      await _inAppPurchase.completePurchase(details);
    }
  }

  Future<SubscriptionStatus> loadStatus() async {
    final box = await _ensureBox();
    final isActive = box.get(_statusKey, defaultValue: false) as bool;
    final planId = box.get(_planKey) as String?;
    final expiryString = box.get(_expiryKey) as String?;
    final expiry = expiryString != null
        ? DateTime.tryParse(expiryString)
        : null;

    final status = SubscriptionStatus(
      isActive: isActive,
      planId: planId,
      expiresAt: expiry,
    ).normalize();

    if (!status.isActive) {
      await saveStatus(SubscriptionStatus.empty);
    }

    return status;
  }

  Future<void> saveStatus(SubscriptionStatus status) async {
    final box = await _ensureBox();
    await box.put(_statusKey, status.isActive);
    if (status.planId != null) {
      await box.put(_planKey, status.planId);
    } else {
      await box.delete(_planKey);
    }

    if (status.expiresAt != null && status.isActive) {
      await box.put(_expiryKey, status.expiresAt!.toIso8601String());
    } else {
      await box.delete(_expiryKey);
    }
  }

  Future<void> clear() async {
    final box = await _ensureBox();
    await box.delete(_statusKey);
    await box.delete(_planKey);
    await box.delete(_expiryKey);
  }

  Future<void> dispose() async {
    await _purchaseUpdatesSubscription?.cancel();
  }

  Future<Box<dynamic>> _ensureBox() async {
    if (Hive.isBoxOpen(subscriptionBoxName)) {
      return Hive.box<dynamic>(subscriptionBoxName);
    }
    return Hive.openBox<dynamic>(subscriptionBoxName);
  }
}
