// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_player_stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GamePlayerStats _$GamePlayerStatsFromJson(Map<String, dynamic> json) =>
    GamePlayerStats(
      team: GamePlayerStatsTeam.fromJson(json['team'] as Map<String, dynamic>),
      groups: (json['groups'] as List<dynamic>)
          .map((e) => GamePlayerStatsGroup.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$GamePlayerStatsToJson(GamePlayerStats instance) =>
    <String, dynamic>{
      'team': instance.team.toJson(),
      'groups': instance.groups.map((e) => e.toJson()).toList(),
    };

GamePlayerStatsTeam _$GamePlayerStatsTeamFromJson(Map<String, dynamic> json) =>
    GamePlayerStatsTeam(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      logo: json['logo'] as String,
    );

Map<String, dynamic> _$GamePlayerStatsTeamToJson(
  GamePlayerStatsTeam instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'logo': instance.logo,
};

GamePlayerStatsGroup _$GamePlayerStatsGroupFromJson(
  Map<String, dynamic> json,
) => GamePlayerStatsGroup(
  name: json['name'] as String,
  players: (json['players'] as List<dynamic>)
      .map((e) => GamePlayerStatsEntry.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$GamePlayerStatsGroupToJson(
  GamePlayerStatsGroup instance,
) => <String, dynamic>{
  'name': instance.name,
  'players': instance.players.map((e) => e.toJson()).toList(),
};

GamePlayerStatsEntry _$GamePlayerStatsEntryFromJson(
  Map<String, dynamic> json,
) => GamePlayerStatsEntry(
  player: GamePlayerStatsPlayer.fromJson(
    json['player'] as Map<String, dynamic>,
  ),
  statistics: (json['statistics'] as List<dynamic>)
      .map((e) => GamePlayerStatistic.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$GamePlayerStatsEntryToJson(
  GamePlayerStatsEntry instance,
) => <String, dynamic>{
  'player': instance.player.toJson(),
  'statistics': instance.statistics.map((e) => e.toJson()).toList(),
};

GamePlayerStatsPlayer _$GamePlayerStatsPlayerFromJson(
  Map<String, dynamic> json,
) => GamePlayerStatsPlayer(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  image: json['image'] as String?,
);

Map<String, dynamic> _$GamePlayerStatsPlayerToJson(
  GamePlayerStatsPlayer instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'image': instance.image,
};

GamePlayerStatistic _$GamePlayerStatisticFromJson(Map<String, dynamic> json) =>
    GamePlayerStatistic(name: json['name'] as String, value: json['value']);

Map<String, dynamic> _$GamePlayerStatisticToJson(
  GamePlayerStatistic instance,
) => <String, dynamic>{'name': instance.name, 'value': instance.value};
