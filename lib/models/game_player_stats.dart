import 'package:json_annotation/json_annotation.dart';

part 'game_player_stats.g.dart';

@JsonSerializable(explicitToJson: true)
class GamePlayerStats {
  const GamePlayerStats({required this.team, required this.groups});

  factory GamePlayerStats.fromJson(Map<String, dynamic> json) =>
      _$GamePlayerStatsFromJson(json);

  final GamePlayerStatsTeam team;
  final List<GamePlayerStatsGroup> groups;

  Map<String, dynamic> toJson() => _$GamePlayerStatsToJson(this);
}

@JsonSerializable()
class GamePlayerStatsTeam {
  const GamePlayerStatsTeam({
    required this.id,
    required this.name,
    required this.logo,
  });

  factory GamePlayerStatsTeam.fromJson(Map<String, dynamic> json) =>
      _$GamePlayerStatsTeamFromJson(json);

  final int id;
  final String name;
  final String logo;

  Map<String, dynamic> toJson() => _$GamePlayerStatsTeamToJson(this);
}

@JsonSerializable(explicitToJson: true)
class GamePlayerStatsGroup {
  const GamePlayerStatsGroup({required this.name, required this.players});

  factory GamePlayerStatsGroup.fromJson(Map<String, dynamic> json) =>
      _$GamePlayerStatsGroupFromJson(json);

  final String name;
  final List<GamePlayerStatsEntry> players;

  Map<String, dynamic> toJson() => _$GamePlayerStatsGroupToJson(this);
}

@JsonSerializable(explicitToJson: true)
class GamePlayerStatsEntry {
  const GamePlayerStatsEntry({required this.player, required this.statistics});

  factory GamePlayerStatsEntry.fromJson(Map<String, dynamic> json) =>
      _$GamePlayerStatsEntryFromJson(json);

  final GamePlayerStatsPlayer player;
  final List<GamePlayerStatistic> statistics;

  Map<String, dynamic> toJson() => _$GamePlayerStatsEntryToJson(this);
}

@JsonSerializable()
class GamePlayerStatsPlayer {
  const GamePlayerStatsPlayer({
    required this.id,
    required this.name,
    this.image,
  });

  factory GamePlayerStatsPlayer.fromJson(Map<String, dynamic> json) =>
      _$GamePlayerStatsPlayerFromJson(json);

  final int id;
  final String name;
  final String? image;

  Map<String, dynamic> toJson() => _$GamePlayerStatsPlayerToJson(this);
}

@JsonSerializable()
class GamePlayerStatistic {
  const GamePlayerStatistic({required this.name, required this.value});

  factory GamePlayerStatistic.fromJson(Map<String, dynamic> json) =>
      _$GamePlayerStatisticFromJson(json);

  final String name;
  final dynamic value;

  Map<String, dynamic> toJson() => _$GamePlayerStatisticToJson(this);
}
