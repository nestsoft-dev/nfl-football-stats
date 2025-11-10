import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/nfl_providers.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  static const String routeName = '/notifications';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncEnabled = ref.watch(notificationsEnabledProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: asyncEnabled.when(
        data: (enabled) => SwitchListTile.adaptive(
          title: const Text('Game reminders'),
          subtitle: const Text('Receive notifications for upcoming games'),
          value: enabled,
          onChanged: (value) async {
            final settings = ref.read(settingsServiceProvider);
            await settings.setNotificationsEnabled(value: value);

            final notificationService = ref.read(notificationServiceProvider);
            if (!value) {
              await notificationService.cancelDailyDigest();
              await notificationService.cancelAllNotifications();
            } else {
              await notificationService.scheduleDailyDigest();
            }

            ref.invalidate(notificationsEnabledProvider);
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              const Text('Unable to load notification settings'),
              const SizedBox(height: 8),
              Text(error.toString(), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => ref.invalidate(notificationsEnabledProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
