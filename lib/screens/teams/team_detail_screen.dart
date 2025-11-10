import 'package:characters/characters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/models.dart';
import '../../providers/nfl_providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/game_card.dart';
import '../games/game_detail_screen.dart';
import '../players/player_detail_screen.dart';
import '../standings/standings_screen.dart';

class TeamDetailArgs {
  const TeamDetailArgs({required this.team, this.season});

  final Team team;
  final int? season;
}

class TeamDetailScreen extends ConsumerWidget {
  const TeamDetailScreen({super.key, required this.args});

  static const routeName = '/team-detail';

  final TeamDetailArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final season = args.season ?? DateTime.now().year;
    final playersAsync = ref.watch(
      playersProvider(PlayersRequest(teamId: args.team.id, season: season)),
    );
    final scheduleAsync = ref.watch(
      scheduleProvider(ScheduleRequest(teamId: args.team.id, season: season)),
    );
    final standingsAsync = ref.watch(standingsProvider(season));

    return Scaffold(
      appBar: AppBar(
        title: Text(args.team.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today_outlined),
            onPressed: () =>
                Navigator.of(context).pushNamed(StandingsScreen.routeName),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(
            playersProvider(
              PlayersRequest(teamId: args.team.id, season: season),
            ),
          );
          ref.invalidate(
            scheduleProvider(
              ScheduleRequest(teamId: args.team.id, season: season),
            ),
          );
          ref.invalidate(standingsProvider(season));
        },
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            _TeamHeader(team: args.team, season: season),
            const SizedBox(height: 16),
            _StandingsSection(team: args.team, standingsAsync: standingsAsync),
            const SizedBox(height: 16),
            _PlayersSection(playersAsync: playersAsync),
            const SizedBox(height: 16),
            _ScheduleSection(scheduleAsync: scheduleAsync),
          ],
        ),
      ),
    );
  }
}

class _TeamHeader extends StatelessWidget {
  const _TeamHeader({required this.team, required this.season});

  final Team team;
  final int season;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: theme.cardColor,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.white,
                radius: 32,
                backgroundImage: team.logo.isNotEmpty
                    ? NetworkImage(team.logo)
                    : null,
                child: team.logo.isEmpty
                    ? Text(
                        team.nickname.substring(0, 1),
                        style: theme.textTheme.headlineSmall,
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      team.name,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${team.conference} • ${team.division}',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Text('Season $season', style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (team.headCoach != null)
            Text(
              'Head Coach: ${team.headCoach}',
              style: theme.textTheme.bodyMedium,
            ),
          if (team.stadium != null) ...[
            const SizedBox(height: 8),
            Text(
              'Stadium: ${team.stadium!.name} • ${team.stadium!.city}, ${team.stadium!.state}',
              style: theme.textTheme.bodyMedium,
            ),
            Text(
              'Capacity: ${team.stadium!.capacity}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _StandingsSection extends StatelessWidget {
  const _StandingsSection({required this.team, required this.standingsAsync});

  final Team team;
  final AsyncValue<List<Standing>> standingsAsync;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return standingsAsync.when(
      data: (standings) {
        final teamStanding = standings
            .where((item) => item.team.id == team.id)
            .cast<Standing?>()
            .firstWhere((element) => element != null, orElse: () => null);
        if (teamStanding == null) {
          return const SizedBox.shrink();
        }
        final stats = teamStanding.stats;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Standings', style: theme.textTheme.titleLarge),
            ),
            const SizedBox(height: 8),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: theme.cardColor,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${teamStanding.conference} • ${teamStanding.division}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      _StatChip(label: 'W', value: stats.wins.toString()),
                      _StatChip(label: 'L', value: stats.losses.toString()),
                      _StatChip(label: 'T', value: stats.ties.toString()),
                      _StatChip(
                        label: 'Win %',
                        value: stats.winPercentage.toStringAsFixed(3),
                      ),
                      _StatChip(label: 'PF', value: stats.pointsFor.toString()),
                      _StatChip(
                        label: 'PA',
                        value: stats.pointsAgainst.toString(),
                      ),
                      if (stats.divisionRank != null)
                        _StatChip(
                          label: 'Div Rank',
                          value: stats.divisionRank.toString(),
                        ),
                      if (stats.conferenceRank != null)
                        _StatChip(
                          label: 'Conf Rank',
                          value: stats.conferenceRank.toString(),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Streak: ${stats.streak}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Padding(
        padding: const EdgeInsets.all(16),
        child: _ErrorBanner(message: 'Unable to load standings', error: error),
      ),
    );
  }
}

class _PlayersSection extends StatelessWidget {
  const _PlayersSection({required this.playersAsync});

  final AsyncValue<List<Player>> playersAsync;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return playersAsync.when(
      data: (players) {
        if (players.isEmpty) {
          return const SizedBox.shrink();
        }
        players.sort((a, b) => a.lastName.compareTo(b.lastName));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Roster', style: theme.textTheme.titleLarge),
            ),
            const SizedBox(height: 8),
            ...players.map(
              (player) => ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.white,
                  backgroundImage: player.photo != null
                      ? NetworkImage(player.photo!)
                      : null,
                  child: player.photo == null
                      ? Text(player.lastName.characters.first)
                      : null,
                ),
                title: Text(player.fullName),
                subtitle: Text(player.position),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).pushNamed(
                    PlayerDetailScreen.routeName,
                    arguments: PlayerDetailArgs(player: player),
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Padding(
        padding: const EdgeInsets.all(16),
        child: _ErrorBanner(message: 'Unable to load roster', error: error),
      ),
    );
  }
}

class _ScheduleSection extends StatelessWidget {
  const _ScheduleSection({required this.scheduleAsync});

  final AsyncValue<List<Game>> scheduleAsync;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return scheduleAsync.when(
      data: (games) {
        if (games.isEmpty) {
          return const SizedBox.shrink();
        }
        games.sort((a, b) => b.date.compareTo(a.date));
        final recentGames = games.take(5).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Recent Games', style: theme.textTheme.titleLarge),
            ),
            const SizedBox(height: 8),
            ...recentGames.map(
              (game) => GameCard(
                game: game,
                onTap: () {
                  Navigator.of(context).pushNamed(
                    GameDetailScreen.routeName,
                    arguments: GameDetailArgs(game: game),
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Padding(
        padding: const EdgeInsets.all(16),
        child: _ErrorBanner(message: 'Unable to load schedule', error: error),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Chip(
      label: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.error});

  final String message;
  final Object error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: theme.colorScheme.error.withOpacity(0.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
          const SizedBox(height: 4),
          Text(error.toString(), style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
