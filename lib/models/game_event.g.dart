// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GameEvent _$GameEventFromJson(Map<String, dynamic> json) => GameEvent(
  quarter: json['quarter'] as String,
  minute: json['minute'] as String,
  team: GameEventTeam.fromJson(json['team'] as Map<String, dynamic>),
  player: GameEventPlayer.fromJson(json['player'] as Map<String, dynamic>),
  type: json['type'] as String,
  comment: json['comment'] as String,
  score: GameEventScore.fromJson(json['score'] as Map<String, dynamic>),
);

Map<String, dynamic> _$GameEventToJson(GameEvent instance) => <String, dynamic>{
  'quarter': instance.quarter,
  'minute': instance.minute,
  'team': instance.team.toJson(),
  'player': instance.player.toJson(),
  'type': instance.type,
  'comment': instance.comment,
  'score': instance.score.toJson(),
};

GameEventTeam _$GameEventTeamFromJson(Map<String, dynamic> json) =>
    GameEventTeam(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      logo: json['logo'] as String,
    );

Map<String, dynamic> _$GameEventTeamToJson(GameEventTeam instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'logo': instance.logo,
    };

GameEventPlayer _$GameEventPlayerFromJson(Map<String, dynamic> json) =>
    GameEventPlayer(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      image: json['image'] as String?,
    );

Map<String, dynamic> _$GameEventPlayerToJson(GameEventPlayer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'image': instance.image,
    };

GameEventScore _$GameEventScoreFromJson(Map<String, dynamic> json) =>
    GameEventScore(
      home: (json['home'] as num).toInt(),
      away: (json['away'] as num).toInt(),
    );

Map<String, dynamic> _$GameEventScoreToJson(GameEventScore instance) =>
    <String, dynamic>{'home': instance.home, 'away': instance.away};
