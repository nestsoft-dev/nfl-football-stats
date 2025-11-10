import 'package:json_annotation/json_annotation.dart';

import 'team.dart';

part 'player.g.dart';

@JsonSerializable(explicitToJson: true)
class Player {
  const Player({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.position,
    required this.team,
    this.number,
    this.height,
    this.weight,
    this.age,
    this.experience,
    this.college,
    this.birthDate,
    this.photo,
    this.stats,
  });

  factory Player.fromJson(Map<String, dynamic> json) => _$PlayerFromJson(json);

  final int id;
  final String firstName;
  final String lastName;
  final String position;
  final TeamSummary team;
  final String? number;
  final String? height;
  final String? weight;
  final int? age;
  final String? experience;
  final String? college;
  final DateTime? birthDate;
  final String? photo;
  final PlayerStats? stats;

  String get fullName => '$firstName $lastName';

  Map<String, dynamic> toJson() => _$PlayerToJson(this);
}

@JsonSerializable()
class PlayerStats {
  const PlayerStats({
    this.gamesPlayed,
    this.passingYards,
    this.rushingYards,
    this.receivingYards,
    this.touchdowns,
    this.tackles,
    this.sacks,
    this.interceptions,
  });

  factory PlayerStats.fromJson(Map<String, dynamic> json) =>
      _$PlayerStatsFromJson(json);

  final int? gamesPlayed;
  final int? passingYards;
  final int? rushingYards;
  final int? receivingYards;
  final int? touchdowns;
  final int? tackles;
  final double? sacks;
  final int? interceptions;

  Map<String, dynamic> toJson() => _$PlayerStatsToJson(this);
}
