// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Team _$TeamFromJson(Map<String, dynamic> json) => Team(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  nickname: json['nickname'] as String,
  code: json['code'] as String,
  city: json['city'] as String,
  division: json['division'] as String,
  conference: json['conference'] as String,
  logo: json['logo'] as String,
  established: (json['established'] as num?)?.toInt(),
  headCoach: json['headCoach'] as String?,
  stadium: json['stadium'] == null
      ? null
      : Stadium.fromJson(json['stadium'] as Map<String, dynamic>),
);

Map<String, dynamic> _$TeamToJson(Team instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'nickname': instance.nickname,
  'code': instance.code,
  'city': instance.city,
  'division': instance.division,
  'conference': instance.conference,
  'logo': instance.logo,
  'established': instance.established,
  'headCoach': instance.headCoach,
  'stadium': instance.stadium?.toJson(),
};

TeamSummary _$TeamSummaryFromJson(Map<String, dynamic> json) => TeamSummary(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  nickname: json['nickname'] as String,
  code: json['code'] as String,
  logo: json['logo'] as String,
);

Map<String, dynamic> _$TeamSummaryToJson(TeamSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'nickname': instance.nickname,
      'code': instance.code,
      'logo': instance.logo,
    };

Stadium _$StadiumFromJson(Map<String, dynamic> json) => Stadium(
  name: json['name'] as String,
  city: json['city'] as String,
  state: json['state'] as String,
  capacity: (json['capacity'] as num).toInt(),
  surface: json['surface'] as String?,
);

Map<String, dynamic> _$StadiumToJson(Stadium instance) => <String, dynamic>{
  'name': instance.name,
  'city': instance.city,
  'state': instance.state,
  'capacity': instance.capacity,
  'surface': instance.surface,
};
