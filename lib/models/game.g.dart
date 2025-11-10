// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Game _$GameFromJson(Map<String, dynamic> json) => Game(
  id: (json['id'] as num).toInt(),
  week: (json['week'] as num).toInt(),
  season: (json['season'] as num).toInt(),
  seasonType: json['seasonType'] as String,
  date: DateTime.parse(json['date'] as String),
  status: $enumDecode(_$GameStatusEnumMap, json['status']),
  venue: Venue.fromJson(json['venue'] as Map<String, dynamic>),
  homeTeam: TeamSummary.fromJson(json['homeTeam'] as Map<String, dynamic>),
  awayTeam: TeamSummary.fromJson(json['awayTeam'] as Map<String, dynamic>),
  homeScore: json['homeScore'] == null
      ? null
      : Score.fromJson(json['homeScore'] as Map<String, dynamic>),
  awayScore: json['awayScore'] == null
      ? null
      : Score.fromJson(json['awayScore'] as Map<String, dynamic>),
  broadcast: json['broadcast'] == null
      ? null
      : Broadcast.fromJson(json['broadcast'] as Map<String, dynamic>),
);

Map<String, dynamic> _$GameToJson(Game instance) => <String, dynamic>{
  'id': instance.id,
  'week': instance.week,
  'season': instance.season,
  'seasonType': instance.seasonType,
  'date': instance.date.toIso8601String(),
  'status': _$GameStatusEnumMap[instance.status]!,
  'venue': instance.venue.toJson(),
  'homeTeam': instance.homeTeam.toJson(),
  'awayTeam': instance.awayTeam.toJson(),
  'homeScore': instance.homeScore?.toJson(),
  'awayScore': instance.awayScore?.toJson(),
  'broadcast': instance.broadcast?.toJson(),
};

const _$GameStatusEnumMap = {
  GameStatus.scheduled: 'scheduled',
  GameStatus.inProgress: 'inprogress',
  GameStatus.halftime: 'halftime',
  GameStatus.finalScore: 'final',
  GameStatus.postponed: 'postponed',
  GameStatus.cancelled: 'cancelled',
};

Venue _$VenueFromJson(Map<String, dynamic> json) => Venue(
  name: json['name'] as String,
  city: json['city'] as String,
  state: json['state'] as String,
);

Map<String, dynamic> _$VenueToJson(Venue instance) => <String, dynamic>{
  'name': instance.name,
  'city': instance.city,
  'state': instance.state,
};

Score _$ScoreFromJson(Map<String, dynamic> json) => Score(
  quarter1: (json['quarter1'] as num?)?.toInt(),
  quarter2: (json['quarter2'] as num?)?.toInt(),
  quarter3: (json['quarter3'] as num?)?.toInt(),
  quarter4: (json['quarter4'] as num?)?.toInt(),
  overtime: (json['overtime'] as num?)?.toInt(),
  total: (json['total'] as num?)?.toInt(),
);

Map<String, dynamic> _$ScoreToJson(Score instance) => <String, dynamic>{
  'quarter1': instance.quarter1,
  'quarter2': instance.quarter2,
  'quarter3': instance.quarter3,
  'quarter4': instance.quarter4,
  'overtime': instance.overtime,
  'total': instance.total,
};

Broadcast _$BroadcastFromJson(Map<String, dynamic> json) => Broadcast(
  network: json['network'] as String?,
  stream: json['stream'] as String?,
);

Map<String, dynamic> _$BroadcastToJson(Broadcast instance) => <String, dynamic>{
  'network': instance.network,
  'stream': instance.stream,
};
