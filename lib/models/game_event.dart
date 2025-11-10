import 'package:json_annotation/json_annotation.dart';

part 'game_event.g.dart';

@JsonSerializable(explicitToJson: true)
class GameEvent {
  const GameEvent({
    required this.quarter,
    required this.minute,
    required this.team,
    required this.player,
    required this.type,
    required this.comment,
    required this.score,
  });

  factory GameEvent.fromJson(Map<String, dynamic> json) =>
      _$GameEventFromJson(json);

  final String quarter;
  final String minute;
  final GameEventTeam team;
  final GameEventPlayer player;
  final String type;
  final String comment;
  final GameEventScore score;

  Map<String, dynamic> toJson() => _$GameEventToJson(this);
}

@JsonSerializable()
class GameEventTeam {
  const GameEventTeam({
    required this.id,
    required this.name,
    required this.logo,
  });

  factory GameEventTeam.fromJson(Map<String, dynamic> json) =>
      _$GameEventTeamFromJson(json);

  final int id;
  final String name;
  final String logo;

  Map<String, dynamic> toJson() => _$GameEventTeamToJson(this);
}

@JsonSerializable()
class GameEventPlayer {
  const GameEventPlayer({required this.id, required this.name, this.image});

  factory GameEventPlayer.fromJson(Map<String, dynamic> json) =>
      _$GameEventPlayerFromJson(json);

  final int id;
  final String name;
  final String? image;

  Map<String, dynamic> toJson() => _$GameEventPlayerToJson(this);
}

@JsonSerializable()
class GameEventScore {
  const GameEventScore({required this.home, required this.away});

  factory GameEventScore.fromJson(Map<String, dynamic> json) =>
      _$GameEventScoreFromJson(json);

  final int home;
  final int away;

  Map<String, dynamic> toJson() => _$GameEventScoreToJson(this);
}
