import 'package:json_annotation/json_annotation.dart';

part 'game_team_stats.g.dart';

@JsonSerializable(explicitToJson: true)
class GameTeamStats {
  const GameTeamStats({required this.team, required this.statistics});

  factory GameTeamStats.fromJson(Map<String, dynamic> json) =>
      _$GameTeamStatsFromJson(json);

  final GameTeamStatsTeam team;
  final Map<String, dynamic> statistics;

  Map<String, dynamic> toJson() => _$GameTeamStatsToJson(this);
}

@JsonSerializable()
class GameTeamStatsTeam {
  const GameTeamStatsTeam({
    required this.id,
    required this.name,
    required this.logo,
  });

  factory GameTeamStatsTeam.fromJson(Map<String, dynamic> json) =>
      _$GameTeamStatsTeamFromJson(json);

  final int id;
  final String name;
  final String logo;

  Map<String, dynamic> toJson() => _$GameTeamStatsTeamToJson(this);
}
