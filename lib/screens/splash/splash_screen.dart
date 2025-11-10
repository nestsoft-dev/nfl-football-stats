import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';

import '../../providers/nfl_providers.dart';
import '../../services/settings_service.dart';
import '../home/home_screen.dart';
import '../onboarding/onboarding_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  static const String routeName = '/';

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(Duration(milliseconds: 5000), _bootstrap);
  }

  Future<void> _bootstrap() async {
    final cache = ref.read(cacheServiceProvider);
    await cache.init();

    final settings = ref.read(settingsServiceProvider);
    final hasOnboarded = await settings.hasCompletedOnboarding();
    final launchCount = await settings.incrementAppLaunchCount();
    final hasRequestedReview = await settings.hasRequestedReview();
    final shouldRequestReview =
        hasOnboarded && launchCount >= 2 && !hasRequestedReview;
    if (!mounted) {
      return;
    }

    String nextRoute;
    if (!hasOnboarded) {
      nextRoute = OnboardingScreen.routeName;
    } else {
      nextRoute = HomeScreen.routeName;
    }

    Navigator.of(context).pushReplacementNamed(nextRoute);

    if (shouldRequestReview) {
      unawaited(_requestReview(settings));
    }
  }

  Future<void> _requestReview(SettingsService settings) async {
    final inAppReview = InAppReview.instance;
    try {
      final isAvailable = await inAppReview.isAvailable();
      if (isAvailable) {
        await inAppReview.requestReview();
        await settings.setRequestedReview(value: true);
      }
    } catch (error, stackTrace) {
      debugPrint('Failed to request in-app review: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              theme.colorScheme.primary,
              theme.colorScheme.primary.withOpacity(0.8),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.sports_football,
              size: 72,
              color: theme.colorScheme.onPrimary,
            ),
            const SizedBox(height: 16),
            Text(
              'NFL Stats',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
