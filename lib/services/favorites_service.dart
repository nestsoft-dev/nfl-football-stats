import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../models/game.dart';

class FavoritesService {
  FavoritesService();

  static const favoritesBoxName = 'favorite_games';

  Box<String> get _box => Hive.box<String>(favoritesBoxName);

  List<Game> loadFavorites() {
    return _box.values
        .map(
          (value) => Game.fromJson(jsonDecode(value) as Map<String, dynamic>),
        )
        .toList();
  }

  bool isFavorite(int gameId) => _box.containsKey(gameId.toString());

  Future<List<Game>> toggleFavorite(Game game) async {
    final key = game.id.toString();
    if (isFavorite(game.id)) {
      await _box.delete(key);
    } else {
      await _box.put(key, jsonEncode(game.toJson()));
    }
    return loadFavorites();
  }

  Future<void> clearAll() => _box.clear();
}
