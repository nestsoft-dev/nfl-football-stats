import 'package:hive_flutter/hive_flutter.dart';

class SettingsService {
  SettingsService();

  static const String settingsBoxName = 'settings';
  static const String onboardingKey = 'completedOnboarding';
  static const String notificationsEnabledKey = 'notificationsEnabled';
  static const String preferredConferenceKey = 'preferredConference';
  static const String preferredTeamIdsKey = 'preferredTeamIds';
  static const String subscriptionActiveKey = 'subscriptionActive';
  static const String subscriptionPlanKey = 'subscriptionPlan';
  static const String appLaunchCountKey = 'appLaunchCount';
  static const String reviewRequestedKey = 'reviewRequested';

  Future<bool> hasCompletedOnboarding() async {
    final box = await _ensureBox();
    return box.get(onboardingKey, defaultValue: false) as bool;
  }

  Future<void> setCompletedOnboarding({required bool value}) async {
    final box = await _ensureBox();
    await box.put(onboardingKey, value);
  }

  Future<bool> notificationsEnabled() async {
    final box = await _ensureBox();
    return box.get(notificationsEnabledKey, defaultValue: true) as bool;
  }

  Future<void> setNotificationsEnabled({required bool value}) async {
    final box = await _ensureBox();
    await box.put(notificationsEnabledKey, value);
  }

  Future<String?> preferredConference() async {
    final box = await _ensureBox();
    final value = box.get(preferredConferenceKey);
    if (value == null) {
      return null;
    }
    return value as String;
  }

  Future<void> setPreferredConference({required String? conference}) async {
    final box = await _ensureBox();
    if (conference == null || conference.isEmpty) {
      await box.delete(preferredConferenceKey);
    } else {
      await box.put(preferredConferenceKey, conference);
    }
  }

  Future<List<int>> preferredTeamIds() async {
    final box = await _ensureBox();
    final values = box.get(preferredTeamIdsKey, defaultValue: <int>[]) as List?;
    if (values == null) {
      return [];
    }
    return values.map((value) => value as int).toList();
  }

  Future<void> setPreferredTeamIds({required List<int> teamIds}) async {
    final box = await _ensureBox();
    await box.put(preferredTeamIdsKey, teamIds);
  }

  Future<bool> isSubscribed() async {
    final box = await _ensureBox();
    return box.get(subscriptionActiveKey, defaultValue: false) as bool;
  }

  Future<void> setSubscriptionStatus({
    required bool isActive,
    String? planId,
  }) async {
    final box = await _ensureBox();
    await box.put(subscriptionActiveKey, isActive);
    if (planId == null) {
      await box.delete(subscriptionPlanKey);
    } else {
      await box.put(subscriptionPlanKey, planId);
    }
  }

  Future<String?> currentPlanId() async {
    final box = await _ensureBox();
    return box.get(subscriptionPlanKey) as String?;
  }

  Future<int> incrementAppLaunchCount() async {
    final box = await _ensureBox();
    final current = box.get(appLaunchCountKey, defaultValue: 0) as int;
    final updated = current + 1;
    await box.put(appLaunchCountKey, updated);
    return updated;
  }

  Future<int> appLaunchCount() async {
    final box = await _ensureBox();
    return box.get(appLaunchCountKey, defaultValue: 0) as int;
  }

  Future<bool> hasRequestedReview() async {
    final box = await _ensureBox();
    return box.get(reviewRequestedKey, defaultValue: false) as bool;
  }

  Future<void> setRequestedReview({required bool value}) async {
    final box = await _ensureBox();
    await box.put(reviewRequestedKey, value);
  }

  Future<Box<dynamic>> _ensureBox() async {
    if (Hive.isBoxOpen(settingsBoxName)) {
      return Hive.box<dynamic>(settingsBoxName);
    }
    return Hive.openBox<dynamic>(settingsBoxName);
  }
}
