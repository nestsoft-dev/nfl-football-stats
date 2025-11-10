import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/nfl_providers.dart';
import 'screens/games/game_detail_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/players/player_detail_screen.dart';
import 'screens/settings/notifications_screen.dart';
import 'screens/standings/standings_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/teams/team_detail_screen.dart';
import 'screens/teams/team_list_screen.dart';
import 'screens/favorites/favorite_games_screen.dart';
import 'screens/subscription/subscription_screen.dart';
import 'widgets/subscription_gate.dart';
import 'theme/app_theme.dart';

class NflStatsApp extends ConsumerWidget {
  const NflStatsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasApiKey = ref.watch(apiKeyAvailableProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NFL Stats',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: SplashScreen.routeName,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case SplashScreen.routeName:
            return MaterialPageRoute<void>(
              builder: (_) => const SplashScreen(),
              settings: settings,
            );
          case OnboardingScreen.routeName:
            return MaterialPageRoute<void>(
              builder: (_) => const OnboardingScreen(),
              settings: settings,
            );
          case HomeScreen.routeName:
            return MaterialPageRoute<void>(
              builder: (_) => SubscriptionGate(
                child: HomeScreen(apiKeyMissing: !hasApiKey),
              ),
              settings: settings,
            );
          case TeamListScreen.routeName:
            return MaterialPageRoute<void>(
              builder: (_) => const SubscriptionGate(
                child: TeamListScreen(),
              ),
              settings: settings,
            );
          case TeamDetailScreen.routeName:
            final args = settings.arguments as TeamDetailArgs;
            return MaterialPageRoute<void>(
              builder: (_) => SubscriptionGate(
                child: TeamDetailScreen(args: args),
              ),
              settings: settings,
            );
          case StandingsScreen.routeName:
            return MaterialPageRoute<void>(
              builder: (_) => const SubscriptionGate(
                child: StandingsScreen(),
              ),
              settings: settings,
            );
          case PlayerDetailScreen.routeName:
            final args = settings.arguments as PlayerDetailArgs;
            return MaterialPageRoute<void>(
              builder: (_) => SubscriptionGate(
                child: PlayerDetailScreen(args: args),
              ),
              settings: settings,
            );
          case GameDetailScreen.routeName:
            final args = settings.arguments as GameDetailArgs;
            return MaterialPageRoute<void>(
              builder: (_) => SubscriptionGate(
                child: GameDetailScreen(args: args),
              ),
              settings: settings,
            );
          case NotificationsScreen.routeName:
            return MaterialPageRoute<void>(
              builder: (_) => const SubscriptionGate(
                child: NotificationsScreen(),
              ),
              settings: settings,
            );
          case FavoriteGamesScreen.routeName:
            return MaterialPageRoute<void>(
              builder: (_) => const SubscriptionGate(
                child: FavoriteGamesScreen(),
              ),
              settings: settings,
            );
          case SubscriptionScreen.routeName:
            return MaterialPageRoute<void>(
              builder: (_) => const SubscriptionScreen(allowDismiss: true),
              settings: settings,
            );
          default:
            return MaterialPageRoute<void>(
              builder: (_) => SubscriptionGate(
                child: HomeScreen(apiKeyMissing: !hasApiKey),
              ),
              settings: settings,
            );
        }
      },
    );
  }
}
