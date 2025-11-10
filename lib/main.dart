import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'services/cache_service.dart';
import 'services/notification_service.dart';
import 'services/settings_service.dart';
import 'services/subscription_service.dart';
import 'services/favorites_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox<String>(CacheService.cacheBoxName);
  await Hive.openBox(SettingsService.settingsBoxName);
  await Hive.openBox<String>(FavoritesService.favoritesBoxName);
  await Hive.openBox<dynamic>(SubscriptionService.subscriptionBoxName);
  await NotificationService.instance.init();
  await MobileAds.instance.initialize();

  runApp(const ProviderScope(child: NflStatsApp()));
}

/*
echo "# nfl-football-stats" >> README.md
git init
git add README.md
git commit -m "first commit"
git branch -M main
git remote add origin https://github.com/nestsoft-dev/nfl-football-stats.git
git push -u origin main
*/