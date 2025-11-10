import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/team.dart';
import '../../providers/nfl_providers.dart';
import '../../theme/app_colors.dart';
import 'team_detail_screen.dart';

class TeamListScreen extends ConsumerWidget {
  const TeamListScreen({super.key});

  static const routeName = '/teams';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncTeams = ref.watch(teamsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('NFL Teams')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(teamsProvider);
        },
        child: asyncTeams.when(
          data: (teams) => _TeamsList(teams: teams),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => _ErrorView(
            error: error,
            onRetry: () => ref.refresh(teamsProvider),
          ),
        ),
      ),
    );
  }
}

class _TeamsList extends StatelessWidget {
  const _TeamsList({required this.teams});

  final List<Team> teams;

  @override
  Widget build(BuildContext context) {
    if (teams.isEmpty) {
      return const _EmptyView();
    }

    teams.sort((a, b) => a.name.compareTo(b.name));

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemBuilder: (context, index) {
        final team = teams[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: AppColors.white,
            backgroundImage: team.logo.isNotEmpty
                ? NetworkImage(team.logo)
                : null,
            child: team.logo.isEmpty
                ? Text(
                    team.nickname.substring(0, 1),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  )
                : null,
          ),
          title: Text(team.name),
          subtitle: Text('${team.conference} • ${team.division}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            Navigator.of(context).pushNamed(
              TeamDetailScreen.routeName,
              arguments: TeamDetailArgs(team: team),
            );
          },
        );
      },
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemCount: teams.length,
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text('No teams available at the moment.'),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text('Unable to load teams.', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
