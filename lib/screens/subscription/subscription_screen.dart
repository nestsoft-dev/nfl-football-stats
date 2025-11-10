import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../providers/nfl_providers.dart';
import '../../models/subscription_state.dart';

class SubscriptionScreen extends ConsumerStatefulWidget {
  const SubscriptionScreen({
    super.key,
    this.allowDismiss = false,
    this.initialPlanId,
  });

  static const routeName = '/subscription';

  final bool allowDismiss;
  final String? initialPlanId;

  @override
  ConsumerState<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends ConsumerState<SubscriptionScreen> {
  late String _selectedPlanId = widget.initialPlanId ?? _planDefaults.first.id;
  bool _isProcessing = false;
  bool _listenerAttached = false;

  void _handleSubscriptionTransition(
    SubscriptionState? previous,
    SubscriptionState next,
  ) {
    if (!mounted) return;

    if (next.errorMessage != null &&
        next.errorMessage!.isNotEmpty &&
        next.errorMessage != previous?.errorMessage) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(next.errorMessage!)));
    }

    if (!next.isProcessing && _isProcessing) {
      setState(() => _isProcessing = false);
    }

    if (next.isSubscribed && widget.allowDismiss) {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    if (!_listenerAttached) {
      _listenerAttached = true;
      ref.listen<SubscriptionState>(
        subscriptionControllerProvider,
        _handleSubscriptionTransition,
      );
    }
    final subscriptionState = ref.watch(subscriptionControllerProvider);

    final resolvedPlans = _planDefaults.map((defaults) {
      ProductDetails? product;
      for (final item in subscriptionState.products) {
        if (item.id == defaults.id) {
          product = item;
          break;
        }
      }

      final description = (product != null && product.description.isNotEmpty)
          ? product.description
          : defaults.description;

      return SubscriptionPlan(
        id: defaults.id,
        title: product?.title ?? defaults.title,
        priceLabel: product?.price ?? defaults.priceLabel,
        description: description,
        badge: defaults.badge,
        productDetails: product,
      );
    }).toList();

    final livePlans = resolvedPlans
        .where((plan) => plan.productDetails != null)
        .toList();
    final plansToShow = livePlans.isNotEmpty ? livePlans : resolvedPlans;

    if (plansToShow.isNotEmpty &&
        plansToShow.every((plan) => plan.id != _selectedPlanId)) {
      _selectedPlanId = plansToShow.first.id;
    }

    final selectedPlan = plansToShow.firstWhere(
      (plan) => plan.id == _selectedPlanId,
      orElse: () => plansToShow.first,
    );

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.primary.withOpacity(0.18),
              theme.scaffoldBackgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                child: Column(
                  children: [
                    _buildHeader(context),
                    const SizedBox(height: 24),
                    _buildFeatureHighlights(theme),
                    const SizedBox(height: 28),
                    if (!subscriptionState.storeAvailable)
                      _StoreUnavailableMessage(
                        onRetry: ref
                            .read(subscriptionControllerProvider.notifier)
                            .refreshProducts,
                      )
                    else if (subscriptionState.isLoading &&
                        subscriptionState.products.isEmpty)
                      const _StoreLoadingPlaceholder()
                    else if (livePlans.isEmpty)
                      _StoreUnavailableMessage(
                        onRetry: ref
                            .read(subscriptionControllerProvider.notifier)
                            .refreshProducts,
                      )
                    else ...[
                      _buildPlanSelector(theme, plansToShow, subscriptionState),
                      const SizedBox(height: 28),
                      _buildActionButtons(
                        context,
                        selectedPlan,
                        subscriptionState,
                      ),
                    ],
                    const SizedBox(height: 20),
                    _buildFinePrint(theme),
                  ],
                ),
              ),
              if (_isProcessing || subscriptionState.isProcessing)
                Positioned.fill(
                  child: Container(
                    color: Colors.black45,
                    alignment: Alignment.center,
                    child: const CircularProgressIndicator(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (widget.allowDismiss)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('Close'),
            ),
          ),
        const SizedBox(height: 12),
        Container(
          height: 96,
          width: 96,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colorScheme.primary,
                colorScheme.primary.withOpacity(0.65),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: colorScheme.primary.withOpacity(0.28),
                blurRadius: 24,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset(
              'assets/icon/app_icon.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                alignment: Alignment.center,
                color: colorScheme.onPrimary.withOpacity(0.1),
                child: Icon(
                  Icons.sports_football,
                  size: 48,
                  color: colorScheme.onPrimary,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'NFL Game Center+',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Unlock premium stats, deep analytics, and real-time alerts for every team you love.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSecondaryFixed,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureHighlights(ThemeData theme) {
    final features = [
      (
        Icons.live_tv_outlined,
        'Live Game Dashboards',
        'Drive charts, red zone alerts, and key play breakdowns as they happen.',
      ),
      (
        Icons.bar_chart_outlined,
        'Elite Analytics',
        'Advanced team and player metrics updated the moment games end.',
      ),
      (
        Icons.notifications_active_outlined,
        'Smart Alerts',
        'Custom kickoff reminders and big-play notifications for your favorites.',
      ),
      (
        Icons.emoji_events_outlined,
        'Playoff Picture',
        'Scenario tracking and conference race insights all season long.',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: features.map((feature) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withOpacity(0.95),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: theme.colorScheme.primary.withOpacity(0.08),
              ),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primary.withOpacity(0.12),
                child: Icon(feature.$1, color: theme.colorScheme.primary),
              ),
              title: Text(
                feature.$2,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(feature.$3, style: theme.textTheme.bodySmall),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPlanSelector(
    ThemeData theme,
    List<SubscriptionPlan> plans,
    SubscriptionState state,
  ) {
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Choose your plan',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...plans.map((plan) {
          final isSelected = plan.id == _selectedPlanId;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: state.isProcessing
                  ? null
                  : () => setState(() => _selectedPlanId = plan.id),
              borderRadius: BorderRadius.circular(22),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: isSelected
                      ? LinearGradient(
                          colors: [
                            colorScheme.primary.withOpacity(0.18),
                            colorScheme.primary.withOpacity(0.05),
                          ],
                        )
                      : null,
                  border: Border.all(
                    color: isSelected
                        ? colorScheme.primary
                        : colorScheme.outline.withOpacity(0.35),
                    width: 1.6,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSelected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: isSelected
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  plan.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (plan.badge != null)
                                Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      child: Text(
                                        plan.badge!,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: colorScheme.onPrimary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            plan.priceLabel,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            plan.description,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    SubscriptionPlan selectedPlan,
    SubscriptionState state,
  ) {
    final theme = Theme.of(context);
    final controller = ref.read(subscriptionControllerProvider.notifier);
    final disableAction =
        _isProcessing || state.isProcessing || !state.storeAvailable;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: disableAction
              ? null
              : () async {
                  final product = selectedPlan.productDetails;
                  if (product == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Store information unavailable. Please try again later.',
                        ),
                      ),
                    );
                    return;
                  }
                  setState(() => _isProcessing = true);
                  await controller.purchase(product);
                },
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: Text(
            'Continue for ${selectedPlan.priceLabel}',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: disableAction
              ? null
              : () {
                  setState(() => _isProcessing = true);
                  controller.restorePurchases();
                },
          child: const Text('Restore purchase'),
        ),
      ],
    );
  }

  Widget _buildFinePrint(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Subscription renews automatically unless canceled at least 24 hours before the end of the current period. Manage your subscription in App Store or Google Play settings.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              TextButton(
                onPressed: () async {
                  await launchUrl(
                    Uri.parse(
                      'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/',
                    ),
                  );
                },
                child: const Text('Terms of Use'),
              ),
              TextButton(
                onPressed: () async {
                  await launchUrl(
                    Uri.parse(
                      'https://www.freeprivacypolicy.com/live/eabcdae4-a6d0-4f4c-ac89-79eba96c5c89',
                    ),
                  );
                },
                child: const Text('Privacy Policy'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class SubscriptionPlan {
  const SubscriptionPlan({
    required this.id,
    required this.title,
    required this.priceLabel,
    required this.description,
    this.badge,
    this.productDetails,
  });

  final String id;
  final String title;
  final String priceLabel;
  final String description;
  final String? badge;
  final ProductDetails? productDetails;
}

class _PlanDefaults {
  const _PlanDefaults({
    required this.id,
    required this.title,
    required this.description,
    required this.priceLabel,
    this.badge,
  });

  final String id;
  final String title;
  final String description;
  final String priceLabel;
  final String? badge;
}

const List<_PlanDefaults> _planDefaults = [
  _PlanDefaults(
    id: 'weekly_nfl',
    title: 'Weekly Blitz',
    description: 'Perfect for primetime matchups and quick updates.',
    priceLabel: '\$2.49 / week',
  ),
  _PlanDefaults(
    id: 'monthly_nfl',
    title: 'Monthly Access',
    description: 'Follow every matchup with live dashboards and alerts.',
    priceLabel: '\$5.99 / month',
    badge: 'Most Popular',
  ),
  _PlanDefaults(
    id: 'yearly_plannfl',
    title: 'Season Pass',
    description: 'Best value for the entire season plus offseason coverage.',
    priceLabel: '\$49.99 / year',
  ),
];

class _StoreUnavailableMessage extends StatelessWidget {
  const _StoreUnavailableMessage({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: colorScheme.error.withOpacity(0.08),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Store unavailable',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.error,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'We couldn’t reach the App Store or Google Play. Check your connection and try again.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.error.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _StoreLoadingPlaceholder extends StatelessWidget {
  const _StoreLoadingPlaceholder();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.primary.withOpacity(0.12)),
        color: colorScheme.surface.withOpacity(0.9),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
            ),
            const SizedBox(height: 16),
            Text(
              'Fetching live subscription plans…',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'This usually takes just a moment.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
