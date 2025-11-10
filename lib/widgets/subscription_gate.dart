import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/nfl_providers.dart';
import '../screens/subscription/subscription_screen.dart';

class SubscriptionGate extends ConsumerWidget {
  const SubscriptionGate({
    super.key,
    required this.child,
    this.allowDismiss = false,
  });

  final Widget child;
  final bool allowDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subState = ref.watch(subscriptionControllerProvider);

    if (subState.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!subState.isSubscribed) {
      return SubscriptionScreen(
        allowDismiss: allowDismiss,
        initialPlanId: subState.subscriptionStatus.planId,
      );
    }

    return child;
  }
}
