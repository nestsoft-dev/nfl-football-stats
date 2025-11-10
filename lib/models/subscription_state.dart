import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../services/subscription_service.dart';

@immutable
class SubscriptionState {
  const SubscriptionState({
    required this.isLoading,
    required this.isProcessing,
    required this.storeAvailable,
    required this.subscriptionStatus,
    required this.products,
    this.errorMessage,
  });

  const SubscriptionState.loading()
    : isLoading = true,
      isProcessing = false,
      storeAvailable = false,
      subscriptionStatus = SubscriptionStatus.empty,
      products = const [],
      errorMessage = null;

  final bool isLoading;
  final bool isProcessing;
  final bool storeAvailable;
  final SubscriptionStatus subscriptionStatus;
  final List<ProductDetails> products;
  final String? errorMessage;

  bool get isSubscribed => subscriptionStatus.isActive;

  SubscriptionState copyWith({
    bool? isLoading,
    bool? isProcessing,
    bool? storeAvailable,
    SubscriptionStatus? subscriptionStatus,
    List<ProductDetails>? products,
    String? errorMessage,
  }) {
    return SubscriptionState(
      isLoading: isLoading ?? this.isLoading,
      isProcessing: isProcessing ?? this.isProcessing,
      storeAvailable: storeAvailable ?? this.storeAvailable,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      products: products ?? this.products,
      errorMessage: errorMessage,
    );
  }
}
