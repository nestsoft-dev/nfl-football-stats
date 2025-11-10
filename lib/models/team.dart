import 'package:json_annotation/json_annotation.dart';

part 'team.g.dart';

@JsonSerializable(explicitToJson: true)
class Team {
  const Team({
    required this.id,
    required this.name,
    required this.nickname,
    required this.code,
    required this.city,
    required this.division,
    required this.conference,
    required this.logo,
    this.established,
    this.headCoach,
    this.stadium,
  });

  factory Team.fromJson(Map<String, dynamic> json) => _$TeamFromJson(json);

  final int id;
  final String name;
  final String nickname;
  final String code;
  final String city;
  final String division;
  final String conference;
  final String logo;
  final int? established;
  final String? headCoach;
  final Stadium? stadium;

  Map<String, dynamic> toJson() => _$TeamToJson(this);
}

@JsonSerializable()
class TeamSummary {
  const TeamSummary({
    required this.id,
    required this.name,
    required this.nickname,
    required this.code,
    required this.logo,
  });

  factory TeamSummary.fromJson(Map<String, dynamic> json) =>
      _$TeamSummaryFromJson(json);

  final int id;
  final String name;
  final String nickname;
  final String code;
  final String logo;

  Map<String, dynamic> toJson() => _$TeamSummaryToJson(this);
}

@JsonSerializable()
class Stadium {
  const Stadium({
    required this.name,
    required this.city,
    required this.state,
    required this.capacity,
    this.surface,
  });

  factory Stadium.fromJson(Map<String, dynamic> json) =>
      _$StadiumFromJson(json);

  final String name;
  final String city;
  final String state;
  final int capacity;
  final String? surface;

  Map<String, dynamic> toJson() => _$StadiumToJson(this);
}
