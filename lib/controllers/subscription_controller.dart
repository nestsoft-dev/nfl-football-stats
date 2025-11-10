import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../models/subscription_state.dart';
import '../services/subscription_service.dart';

const Map<String, Duration> _planDurations = {
  'weekly_nfl': Duration(days: 7),
  'monthly_nfl': Duration(days: 30),
  'yearly_plannfl': Duration(days: 365),
};

class SubscriptionController extends StateNotifier<SubscriptionState> {
  SubscriptionController(this._service)
      : super(const SubscriptionState.loading()) {
    _initialize();
  }

  final SubscriptionService _service;
  late final void Function(List<PurchaseDetails>) _purchaseHandler =
      _handlePurchaseUpdates;

  Future<void> _initialize() async {
    try {
      final init = await _service.initialize(_purchaseHandler);
      final status = await _service.loadStatus();
      state = state.copyWith(
        isLoading: false,
        storeAvailable: init.available,
        products: init.products,
        subscriptionStatus: status,
        errorMessage: init.available ? null : 'Store unavailable',
      );
    } catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
    }
  }

  Future<void> refreshProducts() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    await _initialize();
  }

  Future<void> purchase(ProductDetails product) async {
    if (state.isProcessing) return;
    state = state.copyWith(isProcessing: true, errorMessage: null);
    final started = await _service.purchase(product);
    if (!started) {
      state = state.copyWith(
        isProcessing: false,
        errorMessage: 'Unable to initiate purchase. Please try again.',
      );
    }
  }

  Future<void> restorePurchases() async {
    if (state.isProcessing) return;
    state = state.copyWith(isProcessing: true, errorMessage: null);
    await _service.restorePurchases();
    state = state.copyWith(isProcessing: false);
  }

  void _handlePurchaseUpdates(List<PurchaseDetails> detailsList) async {
    for (final details in detailsList) {
      switch (details.status) {
        case PurchaseStatus.pending:
          state = state.copyWith(isProcessing: true);
          break;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _service.completePurchase(details);
          await _service.saveStatus(
            SubscriptionStatus(
            isActive: true,
            planId: details.productID,
              expiresAt: _planDurations[details.productID] != null
                  ? DateTime.now().add(_planDurations[details.productID]!)
                  : null,
            ),
          );
          final status = await _service.loadStatus();
          state = state.copyWith(
            isProcessing: false,
            subscriptionStatus: status,
            errorMessage: null,
          );
          break;
        case PurchaseStatus.error:
          await _service.completePurchase(details);
          state = state.copyWith(
            isProcessing: false,
            errorMessage: details.error?.message ?? 'Purchase failed.',
          );
          break;
        case PurchaseStatus.canceled:
          state = state.copyWith(isProcessing: false);
          break;
      }
    }
  }

  Future<void> cancelSubscription() async {
    await _service.saveStatus(SubscriptionStatus.empty);
    final status = await _service.loadStatus();
    state = state.copyWith(subscriptionStatus: status);
  }

  Future<void> disposeService() => _service.dispose();
}
