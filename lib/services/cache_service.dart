import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

class CacheService {
  CacheService({Box<String>? box}) : _box = box;

  static const String cacheBoxName = 'api_cache';

  Box<String>? _box;

  Future<void> init() async {
    if (!Hive.isBoxOpen(cacheBoxName)) {
      _box ??= await Hive.openBox<String>(cacheBoxName);
    } else {
      _box ??= Hive.box<String>(cacheBoxName);
    }
  }

  Future<dynamic> get(String key, {Duration? maxAge}) async {
    final box = await _ensureBox();
    final raw = box.get(key);
    if (raw == null) {
      return null;
    }

    final payload = jsonDecode(raw) as Map<String, dynamic>;
    if (maxAge != null) {
      final timestamp = DateTime.tryParse(payload['timestamp'] as String);
      if (timestamp == null || DateTime.now().difference(timestamp) > maxAge) {
        return null;
      }
    }

    return payload['data'];
  }

  Future<void> set(String key, dynamic data) async {
    final box = await _ensureBox();
    final payload = jsonEncode({
      'timestamp': DateTime.now().toUtc().toIso8601String(),
      'data': data,
    });
    await box.put(key, payload);
  }

  Future<void> clearKey(String key) async {
    final box = await _ensureBox();
    await box.delete(key);
  }

  Future<void> clearAll() async {
    final box = await _ensureBox();
    await box.clear();
  }

  Future<Box<String>> _ensureBox() async {
    if (_box != null) {
      return _box!;
    }

    if (!Hive.isBoxOpen(cacheBoxName)) {
      _box = await Hive.openBox<String>(cacheBoxName);
    } else {
      _box = Hive.box<String>(cacheBoxName);
    }
    return _box!;
  }
}
