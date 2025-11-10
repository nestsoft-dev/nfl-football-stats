import 'package:json_annotation/json_annotation.dart';

import 'team.dart';

part 'game.g.dart';

@JsonSerializable(explicitToJson: true)
class Game {
  const Game({
    required this.id,
    required this.week,
    required this.season,
    required this.seasonType,
    required this.date,
    required this.status,
    required this.venue,
    required this.homeTeam,
    required this.awayTeam,
    this.homeScore,
    this.awayScore,
    this.broadcast,
  });

  factory Game.fromJson(Map<String, dynamic> json) => _$GameFromJson(json);

  final int id;
  final int week;
  final int season;
  final String seasonType;
  final DateTime date;
  final GameStatus status;
  final Venue venue;
  final TeamSummary homeTeam;
  final TeamSummary awayTeam;
  final Score? homeScore;
  final Score? awayScore;
  final Broadcast? broadcast;

  Map<String, dynamic> toJson() => _$GameToJson(this);
}

@JsonSerializable()
class Venue {
  const Venue({required this.name, required this.city, required this.state});

  factory Venue.fromJson(Map<String, dynamic> json) => _$VenueFromJson(json);

  final String name;
  final String city;
  final String state;

  Map<String, dynamic> toJson() => _$VenueToJson(this);
}

@JsonSerializable()
class Score {
  const Score({
    this.quarter1,
    this.quarter2,
    this.quarter3,
    this.quarter4,
    this.overtime,
    this.total,
  });

  factory Score.fromJson(Map<String, dynamic> json) => _$ScoreFromJson(json);

  final int? quarter1;
  final int? quarter2;
  final int? quarter3;
  final int? quarter4;
  final int? overtime;
  final int? total;

  Map<String, dynamic> toJson() => _$ScoreToJson(this);
}

@JsonSerializable()
class Broadcast {
  const Broadcast({this.network, this.stream});

  factory Broadcast.fromJson(Map<String, dynamic> json) =>
      _$BroadcastFromJson(json);

  final String? network;
  final String? stream;

  Map<String, dynamic> toJson() => _$BroadcastToJson(this);
}

enum GameStatus {
  @JsonValue('scheduled')
  scheduled,
  @JsonValue('inprogress')
  inProgress,
  @JsonValue('halftime')
  halftime,
  @JsonValue('final')
  finalScore,
  @JsonValue('postponed')
  postponed,
  @JsonValue('cancelled')
  cancelled,
}
