// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_team_stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GameTeamStats _$GameTeamStatsFromJson(Map<String, dynamic> json) =>
    GameTeamStats(
      team: GameTeamStatsTeam.fromJson(json['team'] as Map<String, dynamic>),
      statistics: json['statistics'] as Map<String, dynamic>,
    );

Map<String, dynamic> _$GameTeamStatsToJson(GameTeamStats instance) =>
    <String, dynamic>{
      'team': instance.team.toJson(),
      'statistics': instance.statistics,
    };

GameTeamStatsTeam _$GameTeamStatsTeamFromJson(Map<String, dynamic> json) =>
    GameTeamStatsTeam(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      logo: json['logo'] as String,
    );

Map<String, dynamic> _$GameTeamStatsTeamToJson(GameTeamStatsTeam instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'logo': instance.logo,
    };
