// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Player _$PlayerFromJson(Map<String, dynamic> json) => Player(
  id: (json['id'] as num).toInt(),
  firstName: json['firstName'] as String,
  lastName: json['lastName'] as String,
  position: json['position'] as String,
  team: TeamSummary.fromJson(json['team'] as Map<String, dynamic>),
  number: json['number'] as String?,
  height: json['height'] as String?,
  weight: json['weight'] as String?,
  age: (json['age'] as num?)?.toInt(),
  experience: json['experience'] as String?,
  college: json['college'] as String?,
  birthDate: json['birthDate'] == null
      ? null
      : DateTime.parse(json['birthDate'] as String),
  photo: json['photo'] as String?,
  stats: json['stats'] == null
      ? null
      : PlayerStats.fromJson(json['stats'] as Map<String, dynamic>),
);

Map<String, dynamic> _$PlayerToJson(Player instance) => <String, dynamic>{
  'id': instance.id,
  'firstName': instance.firstName,
  'lastName': instance.lastName,
  'position': instance.position,
  'team': instance.team.toJson(),
  'number': instance.number,
  'height': instance.height,
  'weight': instance.weight,
  'age': instance.age,
  'experience': instance.experience,
  'college': instance.college,
  'birthDate': instance.birthDate?.toIso8601String(),
  'photo': instance.photo,
  'stats': instance.stats?.toJson(),
};

PlayerStats _$PlayerStatsFromJson(Map<String, dynamic> json) => PlayerStats(
  gamesPlayed: (json['gamesPlayed'] as num?)?.toInt(),
  passingYards: (json['passingYards'] as num?)?.toInt(),
  rushingYards: (json['rushingYards'] as num?)?.toInt(),
  receivingYards: (json['receivingYards'] as num?)?.toInt(),
  touchdowns: (json['touchdowns'] as num?)?.toInt(),
  tackles: (json['tackles'] as num?)?.toInt(),
  sacks: (json['sacks'] as num?)?.toDouble(),
  interceptions: (json['interceptions'] as num?)?.toInt(),
);

Map<String, dynamic> _$PlayerStatsToJson(PlayerStats instance) =>
    <String, dynamic>{
      'gamesPlayed': instance.gamesPlayed,
      'passingYards': instance.passingYards,
      'rushingYards': instance.rushingYards,
      'receivingYards': instance.receivingYards,
      'touchdowns': instance.touchdowns,
      'tackles': instance.tackles,
      'sacks': instance.sacks,
      'interceptions': instance.interceptions,
    };
