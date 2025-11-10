import 'package:json_annotation/json_annotation.dart';

import 'team.dart';

part 'standing.g.dart';

@JsonSerializable(explicitToJson: true)
class Standing {
  const Standing({
    required this.season,
    required this.conference,
    required this.division,
    required this.position,
    required this.team,
    required this.stats,
    required this.points,
    required this.records,
  });

  factory Standing.fromJson(Map<String, dynamic> json) =>
      _$StandingFromJson(json);

  final int season;
  final String conference;
  final String division;
  final int? position;
  final TeamSummary team;
  final StandingStats stats;
  final StandingPoints points;
  final StandingRecords records;

  Map<String, dynamic> toJson() => _$StandingToJson(this);
}

@JsonSerializable()
class StandingStats {
  const StandingStats({
    required this.wins,
    required this.losses,
    required this.ties,
    required this.winPercentage,
    required this.pointsFor,
    required this.pointsAgainst,
    required this.streak,
    this.divisionRank,
    this.conferenceRank,
  });

  factory StandingStats.fromJson(Map<String, dynamic> json) =>
      _$StandingStatsFromJson(json);

  final int wins;
  final int losses;
  final int ties;
  final double winPercentage;
  final int pointsFor;
  final int pointsAgainst;
  final String streak;
  final int? divisionRank;
  final int? conferenceRank;

  Map<String, dynamic> toJson() => _$StandingStatsToJson(this);
}

@JsonSerializable()
class StandingPoints {
  const StandingPoints({
    required this.forPoints,
    required this.againstPoints,
    this.difference,
  });

  factory StandingPoints.fromJson(Map<String, dynamic> json) =>
      _$StandingPointsFromJson(json);

  @JsonKey(name: 'for')
  final int forPoints;
  @JsonKey(name: 'against')
  final int againstPoints;
  final int? difference;

  Map<String, dynamic> toJson() => _$StandingPointsToJson(this);
}

@JsonSerializable()
class StandingRecords {
  const StandingRecords({this.home, this.road, this.conference, this.division});

  factory StandingRecords.fromJson(Map<String, dynamic> json) =>
      _$StandingRecordsFromJson(json);

  final String? home;
  final String? road;
  final String? conference;
  final String? division;

  Map<String, dynamic> toJson() => _$StandingRecordsToJson(this);
}
