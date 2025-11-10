import 'dart:developer';

import 'package:dio/dio.dart';

import '../models/models.dart';
import 'cache_service.dart';

class NflApiService {
  NflApiService(this._client, this._cache);

  final Dio _client;
  final CacheService _cache;

  Future<List<Team>> fetchTeams({
    bool forceRefresh = false,
    Duration cacheDuration = const Duration(hours: 12),
    int? season,
    int? teamId,
    int? leagueId = 1,
    String? search,
  }) async {
    final query = <String, dynamic>{
      if (leagueId != null) 'league': leagueId,
      if (season != null) 'season': season,
      if (teamId != null) 'id': teamId,
      if (search != null && search.isNotEmpty) 'search': search,
    };

    if (!query.containsKey('id') && !query.containsKey('search')) {
      query.putIfAbsent('league', () => 1);
    }

    final data = await _get<List<dynamic>>(
      '/teams',
      queryParameters: query,
      cacheKey: _cacheKey('teams', query),
      cacheDuration: cacheDuration,
      forceRefresh: forceRefresh,
    );

    return data
        .map((dynamic item) => _mapTeam(_toJsonMap(item)))
        .toList()
        .cast<Team>();
  }

  Future<List<Game>> fetchSchedule({
    int? week,
    int? season,
    int? teamId,
    String? date,
    Duration cacheDuration = const Duration(minutes: 30),
    bool forceRefresh = false,
  }) async {
    final query = <String, dynamic>{
      if (season != null) 'season': season,
      if (week != null) 'week': week,
      if (teamId != null) 'team': teamId,
      if (date != null && date.isNotEmpty) 'date': date,
    };

    final data = await _get<List<dynamic>>(
      '/games',
      queryParameters: query,
      cacheKey: _cacheKey('games', query),
      cacheDuration: cacheDuration,
      forceRefresh: forceRefresh,
    );

    return data
        .map((dynamic item) => _mapGame(_toJsonMap(item)))
        .toList()
        .cast<Game>();
  }

  Future<List<Standing>> fetchStandings({
    required int season,
    Duration cacheDuration = const Duration(hours: 6),
    bool forceRefresh = false,
  }) async {
    final query = <String, dynamic>{'league': 1, 'season': season};

    final data = await _get<List<dynamic>>(
      '/standings',
      queryParameters: query,
      cacheKey: _cacheKey('standings', query),
      cacheDuration: cacheDuration,
      forceRefresh: forceRefresh,
    );

    return data
        .map((dynamic item) => _mapStanding(_toJsonMap(item)))
        .toList()
        .cast<Standing>();
  }

  Future<List<Player>> fetchPlayers({
    required int teamId,
    int? season,
    Duration cacheDuration = const Duration(hours: 6),
    bool forceRefresh = false,
  }) async {
    final query = <String, dynamic>{
      'team': teamId,
      'league': 1,
      if (season != null) 'season': season,
    };

    final data = await _get<List<dynamic>>(
      '/players',
      queryParameters: query,
      cacheKey: _cacheKey('players', query),
      cacheDuration: cacheDuration,
      forceRefresh: forceRefresh,
    );

    return data
        .map((dynamic item) => _mapPlayer(item as Map<String, dynamic>))
        .toList()
        .cast<Player>();
  }

  Future<List<GameEvent>> fetchGameEvents({
    required int gameId,
    Duration cacheDuration = const Duration(minutes: 5),
    bool forceRefresh = false,
  }) async {
    final query = <String, dynamic>{'id': gameId};

    final data = await _get<List<dynamic>>(
      '/games/events',
      queryParameters: query,
      cacheKey: _cacheKey('game_events', query),
      cacheDuration: cacheDuration,
      forceRefresh: forceRefresh,
    );

    return data
        .map((dynamic item) => _mapGameEvent(_toJsonMap(item)))
        .toList()
        .cast<GameEvent>();
  }

  Future<List<GameTeamStats>> fetchGameTeamStats({
    required int gameId,
    Duration cacheDuration = const Duration(minutes: 10),
    bool forceRefresh = false,
  }) async {
    final query = <String, dynamic>{'id': gameId};

    final data = await _get<List<dynamic>>(
      '/games/statistics/teams',
      queryParameters: query,
      cacheKey: _cacheKey('game_team_stats', query),
      cacheDuration: cacheDuration,
      forceRefresh: forceRefresh,
    );

    return data
        .map((dynamic item) => _mapGameTeamStats(_toJsonMap(item)))
        .toList()
        .cast<GameTeamStats>();
  }

  Future<List<GamePlayerStats>> fetchGamePlayerStats({
    required int gameId,
    Duration cacheDuration = const Duration(minutes: 10),
    bool forceRefresh = false,
  }) async {
    final query = <String, dynamic>{'id': gameId};

    final data = await _get<List<dynamic>>(
      '/games/statistics/players',
      queryParameters: query,
      cacheKey: _cacheKey('game_player_stats', query),
      cacheDuration: cacheDuration,
      forceRefresh: forceRefresh,
    );

    return data
        .map((dynamic item) => _mapGamePlayerStats(_toJsonMap(item)))
        .toList()
        .cast<GamePlayerStats>();
  }

  Future<T> _get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required String cacheKey,
    Duration? cacheDuration,
    bool forceRefresh = false,
  }) async {
    final sanitizedQuery = (queryParameters ?? {})
      ..removeWhere((_, value) => value == null);

    if (!forceRefresh && cacheDuration != null) {
      final cachedData = await _cache.get(cacheKey, maxAge: cacheDuration);
      if (cachedData != null) {
        return cachedData as T;
      }
    }

    try {
      final response = await _client.get<dynamic>(
        path,
        queryParameters: sanitizedQuery,
      );

      final body = response.data;
      final result = _extractResponse(body);
      if (cacheDuration != null) {
        await _cache.set(cacheKey, result);
      }
      return result as T;
    } on DioException catch (error, stackTrace) {
      log(
        'API request failed: ${error.message}',
        error: error,
        stackTrace: stackTrace,
      );
      final cachedData = await _cache.get(cacheKey);
      if (cachedData != null) {
        return cachedData as T;
      }
      rethrow;
    }
  }

  List<dynamic> _extractResponse(dynamic body) {
    if (body is Map<String, dynamic>) {
      final response = body['response'];
      if (response is List) {
        return response;
      }
    }
    if (body is List) {
      return body;
    }
    return const [];
  }

  String _cacheKey(String path, Map<String, dynamic>? params) {
    if (params == null || params.isEmpty) {
      return path;
    }
    final sortedKeys = params.keys.toList()..sort();
    final buffer = StringBuffer(path);
    for (final key in sortedKeys) {
      buffer.write('::$key=${params[key]}');
    }
    return buffer.toString();
  }

  Team _mapTeam(Map<String, dynamic> json) {
    final teamJson = _toJsonMap(json['team']).isNotEmpty
        ? _toJsonMap(json['team'])
        : _toJsonMap(json);
    final leagueJson = _toJsonMap(json['league']);
    final venueJson = _toJsonMap(json['venue']);
    final dynamic coachSource = json['coach'] ?? teamJson['coach'];
    final coachJson = coachSource is Map<String, dynamic>
        ? coachSource
        : coachSource is List && coachSource.isNotEmpty
        ? _toJsonMap(coachSource.first)
        : <String, dynamic>{};
    final coachName =
        coachJson['name'] as String? ??
        (coachSource is String ? coachSource : null);
    final stadiumSource = json['stadium'] ?? teamJson['stadium'];
    final stadiumMap = stadiumSource is Map<String, dynamic>
        ? stadiumSource
        : <String, dynamic>{};

    final division = leagueJson['division'];
    final conference = leagueJson['conference'];

    return Team(
      id: _asInt(teamJson['id']) ?? 0,
      name: teamJson['name'] as String? ?? '',
      nickname:
          teamJson['nickname'] as String? ?? teamJson['name'] as String? ?? '',
      code: teamJson['code'] as String? ?? '',
      city: teamJson['city'] as String? ?? teamJson['region'] as String? ?? '',
      division: _asString(division),
      conference: _asString(conference),
      logo: teamJson['logo'] as String? ?? '',
      established: _asInt(teamJson['founded']),
      headCoach: coachName,
      stadium: _buildStadium(venueJson, stadiumMap, stadiumSource),
    );
  }

  Stadium? _buildStadium(
    Map<String, dynamic> venueJson,
    Map<String, dynamic> stadiumMap,
    dynamic stadiumSource,
  ) {
    if (venueJson.isEmpty && stadiumMap.isEmpty) {
      if (stadiumSource is String && stadiumSource.isNotEmpty) {
        return Stadium(name: stadiumSource, city: '', state: '', capacity: 0);
      }
      return null;
    }

    final data = venueJson.isNotEmpty ? venueJson : stadiumMap;
    return Stadium(
      name:
          data['name'] as String? ??
          (stadiumSource is String ? stadiumSource : ''),
      city: data['city'] as String? ?? '',
      state: data['state'] as String? ?? '',
      capacity: _asInt(data['capacity']) ?? 0,
      surface: data['surface'] as String?,
    );
  }

  Game _mapGame(Map<String, dynamic> json) {
    final core = _toJsonMap(json['game']);
    final base = core.isNotEmpty ? core : json;
    final statusJson = _toJsonMap(base['status']);
    final teamsJson = _toJsonMap(json['teams'])
      ..addAll(_toJsonMap(base['teams']));
    final scoresJson = _toJsonMap(json['scores'])
      ..addAll(_toJsonMap(base['scores']));
    final venueJson = _toJsonMap(base['venue']);
    final broadcasts = json['broadcasts'] ?? base['broadcasts'];

    return Game(
      id: _asInt(base['id']) ?? _asInt(json['id']) ?? 0,
      week: _asInt(base['week']) ?? _asInt(json['week']) ?? 0,
      season:
          _asInt(base['season']) ??
          _asInt(json['season']) ??
          DateTime.now().year,
      seasonType:
          base['seasonType'] as String? ??
          base['gameType'] as String? ??
          json['seasonType'] as String? ??
          json['gameType'] as String? ??
          '',
      date: _parseDate(base),
      status: _mapStatus(
        statusJson['short'] as String? ?? statusJson['long'] as String? ?? '',
      ),
      venue: Venue(
        name: venueJson['name'] as String? ?? '',
        city: venueJson['city'] as String? ?? '',
        state: venueJson['state'] as String? ?? '',
      ),
      homeTeam: _mapTeamSummary(_toJsonMap(teamsJson['home'])),
      awayTeam: _mapTeamSummary(_toJsonMap(teamsJson['away'])),
      homeScore: _mapScore(scoresJson['home']),
      awayScore: _mapScore(scoresJson['away']),
      broadcast: broadcasts is List && broadcasts.isNotEmpty
          ? _mapBroadcast(broadcasts.first)
          : null,
    );
  }

  Standing _mapStanding(Map<String, dynamic> json) {
    final group = _toJsonMap(json['league']);
    final teamJson = _toJsonMap(group['team'] ?? json['team']);
    final statsJson = _toJsonMap(json['stats'])
      ..addAll(_toJsonMap(group['record']))
      ..addAll(
        (json['groups'] is List && (json['groups'] as List).isNotEmpty)
            ? _toJsonMap((json['groups'] as List).first)
            : <String, dynamic>{},
      );
    final pointsJson = _toJsonMap(json['points']);
    final recordsJson = _toJsonMap(json['records']);
    final division = group['division'];
    final conference = group['conference'];
    final dynamic streakSource =
        json['streak'] ??
        _findStat(statsJson, ['streak', 'st']) ??
        _findStat(group, ['streak']);
    final String streakValue = streakSource is String && streakSource.isNotEmpty
        ? streakSource
        : '';

    final pointsFor =
        _asInt(json['pointsFor']) ??
        _asInt(pointsJson['for']) ??
        _asInt(_findStat(statsJson, ['pointsFor'])) ??
        _asInt(_findNested(statsJson, ['points', 'for'])) ??
        0;
    final pointsAgainst =
        _asInt(json['pointsAgainst']) ??
        _asInt(pointsJson['against']) ??
        _asInt(_findStat(statsJson, ['pointsAgainst'])) ??
        _asInt(_findNested(statsJson, ['points', 'against'])) ??
        0;
    final pointsDiff =
        _asInt(pointsJson['difference']) ?? (pointsFor - pointsAgainst);

    return Standing(
      season: _asInt(group['season']) ?? _asInt(json['season']) ?? 0,
      conference: _asString(conference),
      division: _asString(division),
      position:
          _asInt(json['position']) ??
          _asInt(_findStat(statsJson, ['position', 'rank'])) ??
          0,
      team: _mapTeamSummary(teamJson),
      stats: StandingStats(
        wins:
            _asInt(json['won']) ??
            _asInt(_findStat(statsJson, ['wins', 'win'])) ??
            0,
        losses:
            _asInt(json['lost']) ??
            _asInt(_findStat(statsJson, ['losses', 'loss'])) ??
            0,
        ties:
            _asInt(json['ties']) ??
            _asInt(_findStat(statsJson, ['ties', 'tie'])) ??
            0,
        winPercentage:
            _asDouble(_findStat(statsJson, ['winPercentage', 'pct'])) ?? 0,
        pointsFor: pointsFor,
        pointsAgainst: pointsAgainst,
        streak: streakValue,
        divisionRank: _asInt(_findStat(statsJson, ['divisionRank', 'divRank'])),
        conferenceRank: _asInt(
          _findStat(statsJson, ['conferenceRank', 'confRank']),
        ),
      ),
      points: StandingPoints(
        forPoints: pointsFor,
        againstPoints: pointsAgainst,
        difference: pointsDiff,
      ),
      records: StandingRecords(
        home: recordsJson['home'] as String?,
        road: recordsJson['road'] as String?,
        conference: recordsJson['conference'] as String?,
        division: recordsJson['division'] as String?,
      ),
    );
  }

  Player _mapPlayer(Map<String, dynamic> json) {
    final playerJson = json['player'] as Map<String, dynamic>? ?? json;
    final teamJson = json['team'] as Map<String, dynamic>? ?? {};
    final statistics = (json['statistics'] as List<dynamic>?)
        ?.cast<Map<String, dynamic>>();
    final statsMap = statistics != null && statistics.isNotEmpty
        ? statistics.first
        : (json['stats'] as Map<String, dynamic>?);

    return Player(
      id: _asInt(playerJson['id']) ?? 0,
      firstName:
          playerJson['firstname'] as String? ??
          playerJson['firstName'] as String? ??
          '',
      lastName:
          playerJson['lastname'] as String? ??
          playerJson['lastName'] as String? ??
          '',
      position:
          playerJson['position'] as String? ??
          (playerJson['depthChart'] as String? ?? ''),
      team: _mapTeamSummary(teamJson),
      number: (playerJson['number'] ?? playerJson['jersey']).toString(),
      height: playerJson['height'] as String?,
      weight: playerJson['weight'] as String?,
      age: _asInt(playerJson['age']),
      experience: playerJson['experience'] as String?,
      college: playerJson['college'] as String?,
      birthDate: _parseDateTime(
        playerJson['birth']['date'] ??
            playerJson['birthDate'] ??
            playerJson['birth'],
      ),
      photo: playerJson['photo'] as String?,
      stats: statsMap == null
          ? null
          : PlayerStats(
              gamesPlayed: _asInt(
                _findStat(statsMap, ['games', 'gamesPlayed']),
              ),
              passingYards: _asInt(_findNested(statsMap, ['passing', 'yards'])),
              rushingYards: _asInt(_findNested(statsMap, ['rushing', 'yards'])),
              receivingYards: _asInt(
                _findNested(statsMap, ['receiving', 'yards']),
              ),
              touchdowns: _asInt(_findStat(statsMap, ['touchdowns', 'td'])),
              tackles: _asInt(_findNested(statsMap, ['defense', 'tackles'])),
              sacks: _asDouble(_findNested(statsMap, ['defense', 'sacks'])),
              interceptions: _asInt(
                _findNested(statsMap, ['defense', 'interceptions']),
              ),
            ),
    );
  }

  GameEvent _mapGameEvent(Map<String, dynamic> json) {
    return GameEvent(
      quarter: json['quarter'] as String? ?? '',
      minute: json['minute'] as String? ?? '',
      team: GameEventTeam.fromJson(_toJsonMap(json['team'])),
      player: GameEventPlayer.fromJson(_toJsonMap(json['player'])),
      type: json['type'] as String? ?? '',
      comment: json['comment'] as String? ?? '',
      score: GameEventScore.fromJson(_toJsonMap(json['score'])),
    );
  }

  GameTeamStats _mapGameTeamStats(Map<String, dynamic> json) {
    final team = GameTeamStatsTeam.fromJson(_toJsonMap(json['team']));
    final stats = _toJsonMap(json['statistics']);
    return GameTeamStats(team: team, statistics: stats);
  }

  GamePlayerStats _mapGamePlayerStats(Map<String, dynamic> json) {
    final team = GamePlayerStatsTeam.fromJson(_toJsonMap(json['team']));
    final groupsJson = json['groups'];
    final groups = (groupsJson is List)
        ? groupsJson
              .map((group) => GamePlayerStatsGroup.fromJson(_toJsonMap(group)))
              .toList()
        : <GamePlayerStatsGroup>[];
    return GamePlayerStats(team: team, groups: groups);
  }

  TeamSummary _mapTeamSummary(Map<String, dynamic> json) {
    if (json.containsKey('team')) {
      json = (json['team'] as Map<String, dynamic>?) ?? {};
    }

    return TeamSummary(
      id: _asInt(json['id']) ?? 0,
      name: json['name'] as String? ?? '',
      nickname:
          json['nickname'] as String? ??
          json['alias'] as String? ??
          json['name'] as String? ??
          '',
      code: json['code'] as String? ?? json['abbreviation'] as String? ?? '',
      logo: json['logo'] as String? ?? '',
    );
  }

  Score? _mapScore(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return null;
    }
    return Score(
      quarter1: _asInt(json['quarter1'] ?? json['q1']),
      quarter2: _asInt(json['quarter2'] ?? json['q2']),
      quarter3: _asInt(json['quarter3'] ?? json['q3']),
      quarter4: _asInt(json['quarter4'] ?? json['q4']),
      overtime: _asInt(json['ot']),
      total: _asInt(json['total'] ?? json['score']),
    );
  }

  Broadcast? _mapBroadcast(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return null;
    }
    return Broadcast(
      network: json['name'] as String? ?? json['network'] as String?,
      stream: json['url'] as String? ?? json['stream'] as String?,
    );
  }

  GameStatus _mapStatus(String status) {
    switch (status.toLowerCase()) {
      case 'ns':
      case 'not started':
      case 'scheduled':
        return GameStatus.scheduled;
      case 'in progress':
      case 'inprogress':
      case 'inp':
        return GameStatus.inProgress;
      case 'ht':
      case 'halftime':
        return GameStatus.halftime;
      case 'ft':
      case 'final':
      case 'finished':
        return GameStatus.finalScore;
      case 'postponed':
      case 'ppd':
        return GameStatus.postponed;
      case 'cancelled':
      case 'canc':
        return GameStatus.cancelled;
      default:
        return GameStatus.scheduled;
    }
  }

  DateTime _parseDate(Map<String, dynamic> json) {
    final dynamic dateValue =
        json['date'] ??
        json['datetime'] ??
        json['timestamp'] ??
        json['gameDate'];

    if (dateValue is Map<String, dynamic>) {
      final map = dateValue;
      final timestamp = map['timestamp'];
      final combined = map['date'] as String?;
      final time = map['time'] as String?;
      final parsedTimestamp = _parseDateTime(timestamp);
      if (parsedTimestamp != null) {
        return parsedTimestamp;
      }
      if (combined != null && time != null) {
        final maybeParsed = DateTime.tryParse('$combined $time');
        if (maybeParsed != null) {
          return maybeParsed;
        }
      }
      if (combined != null) {
        final maybeParsed = DateTime.tryParse(combined);
        if (maybeParsed != null) {
          return maybeParsed;
        }
      }
    } else {
      final parsed = _parseDateTime(dateValue);
      if (parsed != null) {
        return parsed;
      }
    }

    return DateTime.now();
  }

  DateTime? _parseDateTime(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is DateTime) {
      return value.toUtc();
    }
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value * 1000, isUtc: true);
    }
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  dynamic _findStat(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value != null) {
        return value;
      }
    }
    return null;
  }

  dynamic _findNested(Map<String, dynamic> json, List<String> path) {
    dynamic current = json;
    for (final segment in path) {
      if (current is Map<String, dynamic>) {
        current = current[segment];
      } else {
        return null;
      }
    }
    return current;
  }

  int? _asInt(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String && value.isNotEmpty) {
      return int.tryParse(value);
    }
    return null;
  }

  double? _asDouble(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is double) {
      return value;
    }
    if (value is num) {
      return value.toDouble();
    }
    if (value is String && value.isNotEmpty) {
      return double.tryParse(value);
    }
    return null;
  }

  String _asString(dynamic value) {
    if (value is String) {
      return value;
    }
    if (value is Map<String, dynamic>) {
      return value['name'] as String? ?? '';
    }
    return '';
  }

  Map<String, dynamic> _toJsonMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.map((key, dynamic val) => MapEntry(key.toString(), val));
    }
    return <String, dynamic>{};
  }
}
