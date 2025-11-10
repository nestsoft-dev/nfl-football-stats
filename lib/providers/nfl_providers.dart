import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../services/cache_service.dart';
import '../services/nfl_api_service.dart';
import '../services/notification_service.dart';
import '../services/settings_service.dart';
import '../services/favorites_service.dart';
import '../services/subscription_service.dart';
import '../controllers/subscription_controller.dart';
import '../models/subscription_state.dart';
import '../utils/api_config.dart';

final dioProvider = Provider<Dio>((ref) {
  final options = BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    headers: {
      'x-apisports-key': ApiConfig.apiKey,
      'Accept': 'application/json',
    },
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 20),
  );
  final dio = Dio(options);
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        if (ApiConfig.hasApiKey) {
          options.headers['x-apisports-key'] = ApiConfig.apiKey;
        }
        handler.next(options);
      },
    ),
  );
  return dio;
});

final cacheServiceProvider = Provider<CacheService>((ref) {
  final cache = CacheService();
  return cache;
});

final nflApiServiceProvider = Provider<NflApiService>((ref) {
  final dio = ref.watch(dioProvider);
  final cache = ref.watch(cacheServiceProvider);
  return NflApiService(dio, cache);
});

final settingsServiceProvider = Provider<SettingsService>((ref) {
  return SettingsService();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService.instance;
});

final subscriptionServiceProvider = Provider<SubscriptionService>((ref) {
  final service = SubscriptionService();
  ref.onDispose(() {
    service.dispose();
  });
  return service;
});

final subscriptionControllerProvider =
    StateNotifierProvider<SubscriptionController, SubscriptionState>((ref) {
      final service = ref.watch(subscriptionServiceProvider);
      return SubscriptionController(service);
    });

final favoritesServiceProvider = Provider<FavoritesService>((ref) {
  return FavoritesService();
});

class FavoriteGamesNotifier extends StateNotifier<List<Game>> {
  FavoriteGamesNotifier(this._service) : super(_service.loadFavorites());

  final FavoritesService _service;

  Future<void> toggle(Game game) async {
    state = await _service.toggleFavorite(game);
  }

  bool isFavorite(Game game) => _service.isFavorite(game.id);

  Future<void> clearFavorites() async {
    await _service.clearAll();
    state = const [];
  }
}

final favoriteGamesProvider =
    StateNotifierProvider<FavoriteGamesNotifier, List<Game>>((ref) {
      final service = ref.watch(favoritesServiceProvider);
      return FavoriteGamesNotifier(service);
    });

final favoriteGameIdsProvider = Provider<Set<int>>((ref) {
  final favorites = ref.watch(favoriteGamesProvider);
  return favorites.map((game) => game.id).toSet();
});

final notificationsEnabledProvider = FutureProvider.autoDispose<bool>((
  ref,
) async {
  final settings = ref.watch(settingsServiceProvider);
  return settings.notificationsEnabled();
});

final teamsProvider = FutureProvider.autoDispose<List<Team>>((ref) async {
  final service = ref.watch(nflApiServiceProvider);
  return service.fetchTeams();
});

final standingsProvider = FutureProvider.family
    .autoDispose<List<Standing>, int>((ref, season) async {
      final service = ref.watch(nflApiServiceProvider);
      return service.fetchStandings(season: season);
    });

final scheduleProvider = FutureProvider.family
    .autoDispose<List<Game>, ScheduleRequest>((ref, request) async {
      final service = ref.watch(nflApiServiceProvider);
      return service.fetchSchedule(
        week: request.week,
        season: request.season,
        teamId: request.teamId,
        date: request.date,
      );
    });

final playersProvider = FutureProvider.family
    .autoDispose<List<Player>, PlayersRequest>((ref, request) async {
      final service = ref.watch(nflApiServiceProvider);
      return service.fetchPlayers(
        teamId: request.teamId,
        season: request.season,
      );
    });

final gameEventsProvider = FutureProvider.family
    .autoDispose<List<GameEvent>, int>((ref, gameId) async {
      final service = ref.watch(nflApiServiceProvider);
      return service.fetchGameEvents(gameId: gameId);
    });

final gameTeamStatsProvider = FutureProvider.family
    .autoDispose<List<GameTeamStats>, int>((ref, gameId) async {
      final service = ref.watch(nflApiServiceProvider);
      return service.fetchGameTeamStats(gameId: gameId);
    });

final gamePlayerStatsProvider = FutureProvider.family
    .autoDispose<List<GamePlayerStats>, int>((ref, gameId) async {
      final service = ref.watch(nflApiServiceProvider);
      return service.fetchGamePlayerStats(gameId: gameId);
    });

final teamByIdProvider = FutureProvider.family.autoDispose<Team?, int>((
  ref,
  teamId,
) async {
  final service = ref.watch(nflApiServiceProvider);
  final teams = await service.fetchTeams(teamId: teamId, leagueId: null);
  if (teams.isEmpty) {
    return null;
  }
  return teams.first;
});

final apiKeyAvailableProvider = Provider<bool>((ref) {
  return ApiConfig.hasApiKey;
});

@immutable
class ScheduleRequest {
  const ScheduleRequest({this.season, this.week, this.teamId, this.date});

  final int? season;
  final int? week;
  final int? teamId;
  final String? date;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ScheduleRequest &&
        other.season == season &&
        other.week == week &&
        other.teamId == teamId &&
        other.date == date;
  }

  @override
  int get hashCode => Object.hash(season, week, teamId, date);
}

@immutable
class PlayersRequest {
  const PlayersRequest({required this.teamId, this.season});

  final int teamId;
  final int? season;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PlayersRequest &&
        other.teamId == teamId &&
        other.season == season;
  }

  @override
  int get hashCode => Object.hash(teamId, season);
}
