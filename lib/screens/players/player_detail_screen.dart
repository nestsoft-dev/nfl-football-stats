import 'package:characters/characters.dart';
import 'package:flutter/material.dart';

import '../../models/player.dart';
import '../../theme/app_colors.dart';

class PlayerDetailArgs {
  const PlayerDetailArgs({required this.player});

  final Player player;
}

class PlayerDetailScreen extends StatelessWidget {
  const PlayerDetailScreen({super.key, required this.args});

  static const routeName = '/player-detail';

  final PlayerDetailArgs args;

  @override
  Widget build(BuildContext context) {
    final player = args.player;
    final theme = Theme.of(context);
    final stats = player.stats;

    return Scaffold(
      appBar: AppBar(title: Text(player.fullName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: AppColors.white,
                    backgroundImage: player.photo != null
                        ? NetworkImage(player.photo!)
                        : null,
                    child: player.photo == null
                        ? Text(
                            player.firstName.characters.first +
                                player.lastName.characters.first,
                            style: theme.textTheme.headlineSmall,
                          )
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    player.fullName,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${player.position} • ${player.team.nickname}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  if (player.number != null) ...[
                    const SizedBox(height: 8),
                    Chip(label: Text('#${player.number}')),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bio', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  _InfoRow(label: 'Age', value: player.age?.toString()),
                  _InfoRow(label: 'Height', value: player.height),
                  _InfoRow(label: 'Weight', value: player.weight),
                  _InfoRow(label: 'Experience', value: player.experience),
                  _InfoRow(label: 'College', value: player.college),
                  _InfoRow(
                    label: 'Birth Date',
                    value: player.birthDate != null
                        ? '${player.birthDate!.month}/${player.birthDate!.day}/${player.birthDate!.year}'
                        : null,
                  ),
                ],
              ),
            ),
          ),
          if (stats != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Stats', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        _StatChip(
                          label: 'Games',
                          value: stats.gamesPlayed?.toString(),
                        ),
                        _StatChip(
                          label: 'Pass Yds',
                          value: stats.passingYards?.toString(),
                        ),
                        _StatChip(
                          label: 'Rush Yds',
                          value: stats.rushingYards?.toString(),
                        ),
                        _StatChip(
                          label: 'Rec Yds',
                          value: stats.receivingYards?.toString(),
                        ),
                        _StatChip(
                          label: 'TD',
                          value: stats.touchdowns?.toString(),
                        ),
                        _StatChip(
                          label: 'Tackles',
                          value: stats.tackles?.toString(),
                        ),
                        _StatChip(
                          label: 'Sacks',
                          value: stats.sacks?.toString(),
                        ),
                        _StatChip(
                          label: 'INT',
                          value: stats.interceptions?.toString(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    if (value == null || value!.isEmpty) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodyMedium),
          Text(value!, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    if (value == null || value!.isEmpty) {
      return const SizedBox.shrink();
    }
    return Chip(
      label: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value!, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(label),
        ],
      ),
    );
  }
}
