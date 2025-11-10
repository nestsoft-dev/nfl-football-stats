// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'standing.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Standing _$StandingFromJson(Map<String, dynamic> json) => Standing(
  season: (json['season'] as num).toInt(),
  conference: json['conference'] as String,
  division: json['division'] as String,
  position: (json['position'] as num?)?.toInt(),
  team: TeamSummary.fromJson(json['team'] as Map<String, dynamic>),
  stats: StandingStats.fromJson(json['stats'] as Map<String, dynamic>),
  points: StandingPoints.fromJson(json['points'] as Map<String, dynamic>),
  records: StandingRecords.fromJson(json['records'] as Map<String, dynamic>),
);

Map<String, dynamic> _$StandingToJson(Standing instance) => <String, dynamic>{
  'season': instance.season,
  'conference': instance.conference,
  'division': instance.division,
  'position': instance.position,
  'team': instance.team.toJson(),
  'stats': instance.stats.toJson(),
  'points': instance.points.toJson(),
  'records': instance.records.toJson(),
};

StandingStats _$StandingStatsFromJson(Map<String, dynamic> json) =>
    StandingStats(
      wins: (json['wins'] as num).toInt(),
      losses: (json['losses'] as num).toInt(),
      ties: (json['ties'] as num).toInt(),
      winPercentage: (json['winPercentage'] as num).toDouble(),
      pointsFor: (json['pointsFor'] as num).toInt(),
      pointsAgainst: (json['pointsAgainst'] as num).toInt(),
      streak: json['streak'] as String,
      divisionRank: (json['divisionRank'] as num?)?.toInt(),
      conferenceRank: (json['conferenceRank'] as num?)?.toInt(),
    );

Map<String, dynamic> _$StandingStatsToJson(StandingStats instance) =>
    <String, dynamic>{
      'wins': instance.wins,
      'losses': instance.losses,
      'ties': instance.ties,
      'winPercentage': instance.winPercentage,
      'pointsFor': instance.pointsFor,
      'pointsAgainst': instance.pointsAgainst,
      'streak': instance.streak,
      'divisionRank': instance.divisionRank,
      'conferenceRank': instance.conferenceRank,
    };

StandingPoints _$StandingPointsFromJson(Map<String, dynamic> json) =>
    StandingPoints(
      forPoints: (json['for'] as num).toInt(),
      againstPoints: (json['against'] as num).toInt(),
      difference: (json['difference'] as num?)?.toInt(),
    );

Map<String, dynamic> _$StandingPointsToJson(StandingPoints instance) =>
    <String, dynamic>{
      'for': instance.forPoints,
      'against': instance.againstPoints,
      'difference': instance.difference,
    };

StandingRecords _$StandingRecordsFromJson(Map<String, dynamic> json) =>
    StandingRecords(
      home: json['home'] as String?,
      road: json['road'] as String?,
      conference: json['conference'] as String?,
      division: json['division'] as String?,
    );

Map<String, dynamic> _$StandingRecordsToJson(StandingRecords instance) =>
    <String, dynamic>{
      'home': instance.home,
      'road': instance.road,
      'conference': instance.conference,
      'division': instance.division,
    };
