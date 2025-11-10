import 'package:characters/characters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../models/game.dart';
import '../../models/game_event.dart';
import '../../models/game_player_stats.dart';
import '../../models/game_team_stats.dart';
import '../../providers/nfl_providers.dart';
import '../../widgets/game_card.dart';
import '../../widgets/native_ad_tile.dart';
import '../../services/ad_helper.dart';

class GameDetailArgs {
  const GameDetailArgs({required this.game});

  final Game game;
}

class GameDetailScreen extends ConsumerStatefulWidget {
  const GameDetailScreen({super.key, required this.args});

  static const routeName = '/game-detail';

  final GameDetailArgs args;

  @override
  ConsumerState<GameDetailScreen> createState() => _GameDetailScreenState();
}

class _GameDetailScreenState extends ConsumerState<GameDetailScreen> {
  BannerAd? _bannerAd;
  bool _bannerReady = false;

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: AdHelper.gameDetailBannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _bannerReady = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          setState(() {
            _bannerReady = false;
          });
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.args.game;
    final eventsAsync = ref.watch(gameEventsProvider(game.id));
    final teamStatsAsync = ref.watch(gameTeamStatsProvider(game.id));
    final playerStatsAsync = ref.watch(gamePlayerStatsProvider(game.id));
    final favoriteIds = ref.watch(favoriteGameIdsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('${game.homeTeam.nickname} vs ${game.awayTeam.nickname}'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(gameEventsProvider(game.id));
          ref.invalidate(gameTeamStatsProvider(game.id));
          ref.invalidate(gamePlayerStatsProvider(game.id));
        },
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const SizedBox(height: 12),
            GameCard(
              game: game,
              onTap: null,
              onHomeTap: () =>
                  _showTeamInfoBottomSheet(context, ref, game.homeTeam.id),
              onAwayTap: () =>
                  _showTeamInfoBottomSheet(context, ref, game.awayTeam.id),
              isFavorite: favoriteIds.contains(game.id),
              onFavoriteToggle: () =>
                  ref.read(favoriteGamesProvider.notifier).toggle(game),
            ),
            const NativeAdTile(),
            const SizedBox(height: 16),
            playerStatsAsync.when(
              data: (stats) {
                if (stats.isEmpty) {
                  return const _EmptyPlayerStats();
                }
                return _PlayerStatsSection(
                  game: game,
                  stats: stats,
                  onTeamTap: (teamId) =>
                      _showTeamInfoBottomSheet(context, ref, teamId),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, stackTrace) => _ErrorView(
                error: error,
                onRetry: () => ref.refresh(gamePlayerStatsProvider(game.id)),
              ),
            ),
            const SizedBox(height: 16),
            teamStatsAsync.when(
              data: (stats) {
                if (stats.isEmpty) {
                  return const _EmptyTeamStats();
                }
                return _TeamStatsSection(
                  game: game,
                  stats: stats,
                  onTeamTap: (teamId) =>
                      _showTeamInfoBottomSheet(context, ref, teamId),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, stackTrace) => _ErrorView(
                error: error,
                onRetry: () => ref.refresh(gameTeamStatsProvider(game.id)),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Play-by-Play',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 8),
            eventsAsync.when(
              data: (events) {
                if (events.isEmpty) {
                  return const _EmptyEvents();
                }
                final grouped = _groupEvents(events);
                return Column(
                  children: grouped.entries.map((entry) {
                    final quarter = entry.key;
                    final quarterEvents = entry.value;
                    return _QuarterSection(
                      quarter: quarter,
                      events: quarterEvents,
                    );
                  }).toList(),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, stackTrace) => _ErrorView(
                error: error,
                onRetry: () => ref.refresh(gameEventsProvider(game.id)),
              ),
            ),
            if (_bannerReady && _bannerAd != null)
              SizedBox(
                height: _bannerAd!.size.height.toDouble(),
                child: AdWidget(ad: _bannerAd!),
              ),
          ],
        ),
      ),
    );
  }

  Map<String, List<GameEvent>> _groupEvents(List<GameEvent> events) {
    final Map<String, List<GameEvent>> grouped = {};
    for (final event in events) {
      grouped.putIfAbsent(event.quarter, () => []);
      grouped[event.quarter]!.add(event);
    }
    for (final list in grouped.values) {
      list.sort((a, b) {
        final timeA = _parseGameTime(a.minute);
        final timeB = _parseGameTime(b.minute);
        return timeA.compareTo(timeB);
      });
    }
    return grouped;
  }

  Duration _parseGameTime(String value) {
    final parts = value.split(':');
    if (parts.length == 2) {
      final minutes = int.tryParse(parts[0]) ?? 0;
      final seconds = int.tryParse(parts[1]) ?? 0;
      return Duration(minutes: minutes, seconds: seconds);
    }
    return Duration.zero;
  }

  void _showTeamInfoBottomSheet(
    BuildContext context,
    WidgetRef ref,
    int teamId,
  ) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _TeamInfoSheet(teamId: teamId),
    );
  }
}

class _QuarterSection extends StatelessWidget {
  const _QuarterSection({required this.quarter, required this.events});

  final String quarter;
  final List<GameEvent> events;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                quarter,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...events.map((event) => _EventTile(event: event)),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({required this.event});

  final GameEvent event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final teamName = event.team.name;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundImage: event.team.logo.isNotEmpty
                ? NetworkImage(event.team.logo)
                : null,
            child: event.team.logo.isEmpty
                ? Text(teamName.characters.first.toUpperCase())
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (event.minute.isNotEmpty)
                      Text(event.minute, style: theme.textTheme.bodySmall),
                    if (event.minute.isNotEmpty) const SizedBox(width: 8),
                    Chip(
                      label: Text(event.type.toUpperCase()),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(event.comment, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text(
                  '${teamName} • ${event.player.name}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Score: ${event.score.home} - ${event.score.away}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyEvents extends StatelessWidget {
  const _EmptyEvents();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Center(
        child: Text('No play-by-play data available for this game.'),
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
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, color: theme.colorScheme.error),
          const SizedBox(height: 12),
          Text(
            'Unable to load events.',
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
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
    );
  }
}

class _TeamStatsSection extends StatelessWidget {
  const _TeamStatsSection({
    required this.game,
    required this.stats,
    required this.onTeamTap,
  });

  final Game game;
  final List<GameTeamStats> stats;
  final void Function(int teamId) onTeamTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final homeStats = _teamStatsFor(stats, game.homeTeam.id);
    final awayStats = _teamStatsFor(stats, game.awayTeam.id);

    if (homeStats == null && awayStats == null) {
      return const _EmptyTeamStats();
    }

    final comparison = _buildComparisonData(homeStats, awayStats);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _TeamChip(
                    name: game.awayTeam.nickname,
                    logo: game.awayTeam.logo,
                    score: game.awayScore?.total,
                    alignment: CrossAxisAlignment.start,
                    onTap: () => onTeamTap(game.awayTeam.id),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'Team Comparison',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${game.seasonType.toUpperCase()} • Week ${game.week}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  _TeamChip(
                    name: game.homeTeam.nickname,
                    logo: game.homeTeam.logo,
                    score: game.homeScore?.total,
                    alignment: CrossAxisAlignment.end,
                    onTap: () => onTeamTap(game.homeTeam.id),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (comparison.isNotEmpty)
                ...comparison.map(
                  (stat) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: _StatComparisonRow(
                      label: stat.label,
                      awayDisplay: stat.awayDisplay,
                      homeDisplay: stat.homeDisplay,
                      awayValue: stat.awayValue,
                      homeValue: stat.homeValue,
                      accent: colorScheme.primary,
                    ),
                  ),
                )
              else
                const _EmptyTeamStats(),
            ],
          ),
        ),
      ),
    );
  }

  GameTeamStats? _teamStatsFor(List<GameTeamStats> stats, int teamId) {
    for (final stat in stats) {
      if (stat.team.id == teamId) {
        return stat;
      }
    }
    return null;
  }

  List<_StatComparisonData> _buildComparisonData(
    GameTeamStats? home,
    GameTeamStats? away,
  ) {
    final homeMap = home != null ? _flattenStats(home.statistics) : {};
    final awayMap = away != null ? _flattenStats(away.statistics) : {};

    final labels = {...homeMap.keys, ...awayMap.keys}.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    final List<_StatComparisonData> data = [];
    for (final key in labels) {
      final homeValue = homeMap[key];
      final awayValue = awayMap[key];

      if (homeValue == null && awayValue == null) {
        continue;
      }

      data.add(
        _StatComparisonData(
          label: _formatStatLabel(key),
          homeValue: _tryParseDouble(homeValue),
          awayValue: _tryParseDouble(awayValue),
          homeDisplay: _formatStatValue(homeValue),
          awayDisplay: _formatStatValue(awayValue),
        ),
      );
    }
    return data;
  }

  Map<String, dynamic> _flattenStats(Map<String, dynamic> source) {
    final result = <String, dynamic>{};
    void walk(String prefix, dynamic value) {
      if (value is Map<String, dynamic>) {
        value.forEach((key, nested) {
          final nextKey = prefix.isEmpty ? key : '$prefix • $key';
          walk(nextKey, nested);
        });
      } else if (value != null) {
        result[prefix] = value;
      }
    }

    source.forEach((key, value) {
      walk(key, value);
    });

    return result;
  }

  String _formatStatLabel(String raw) {
    return raw
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  String _formatStatValue(dynamic value) {
    if (value == null) {
      return '-';
    }
    if (value is num) {
      final isInt = value == value.roundToDouble();
      return isInt ? value.toStringAsFixed(0) : value.toStringAsFixed(1);
    }
    return value.toString();
  }

  double? _tryParseDouble(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value.replaceAll('%', ''));
    }
    return null;
  }
}

class _StatComparisonData {
  const _StatComparisonData({
    required this.label,
    required this.homeValue,
    required this.awayValue,
    required this.homeDisplay,
    required this.awayDisplay,
  });

  final String label;
  final double? homeValue;
  final double? awayValue;
  final String homeDisplay;
  final String awayDisplay;
}

class _TeamChip extends StatelessWidget {
  const _TeamChip({
    required this.name,
    required this.logo,
    required this.score,
    required this.alignment,
    required this.onTap,
  });

  final String name;
  final String logo;
  final int? score;
  final CrossAxisAlignment alignment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundImage: logo.isNotEmpty ? NetworkImage(logo) : null,
            child: logo.isEmpty
                ? Text(
                    name.characters.first.toUpperCase(),
                    style: theme.textTheme.titleMedium,
                  )
                : null,
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (score != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  child: Text(
                    score.toString(),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatComparisonRow extends StatelessWidget {
  const _StatComparisonRow({
    required this.label,
    required this.awayDisplay,
    required this.homeDisplay,
    required this.awayValue,
    required this.homeValue,
    required this.accent,
  });

  final String label;
  final String awayDisplay;
  final String homeDisplay;
  final double? awayValue;
  final double? homeValue;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = (awayValue ?? 0) + (homeValue ?? 0);
    final hasProgress = total > 0;
    final awayShare = hasProgress ? (awayValue ?? 0) / total : 0.5;
    final homeShare = hasProgress ? (homeValue ?? 0) / total : 0.5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                awayDisplay,
                style: theme.textTheme.labelLarge,
                textAlign: TextAlign.left,
              ),
            ),
            SizedBox(
              width: 140,
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Expanded(
              child: Text(
                homeDisplay,
                style: theme.textTheme.labelLarge,
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 6,
            child: Row(
              children: [
                Expanded(
                  flex: _progressFlex(awayShare),
                  child: Container(color: accent.withOpacity(0.35)),
                ),
                Expanded(
                  flex: _progressFlex(homeShare),
                  child: Container(color: accent),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  int _progressFlex(double share) {
    final value = (share * 1000).round();
    if (value <= 0) {
      return 1;
    }
    return value;
  }
}

class _EmptyTeamStats extends StatelessWidget {
  const _EmptyTeamStats();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text('No team statistics available for this game.'),
    );
  }
}

class _PlayerStatsSection extends StatefulWidget {
  const _PlayerStatsSection({
    required this.game,
    required this.stats,
    required this.onTeamTap,
  });

  final Game game;
  final List<GamePlayerStats> stats;
  final void Function(int teamId) onTeamTap;

  @override
  State<_PlayerStatsSection> createState() => _PlayerStatsSectionState();
}

class _PlayerStatsSectionState extends State<_PlayerStatsSection> {
  late final List<_TeamPlayerStats> _teams;
  int _selectedIndex = 0;
  final Map<int, Set<String>> _expandedGroups = {};

  @override
  void initState() {
    super.initState();
    _teams = _buildTeams();
  }

  List<_TeamPlayerStats> _buildTeams() {
    final List<_TeamPlayerStats> result = [];
    for (final stat in widget.stats) {
      final team = stat.team;
      result.add(
        _TeamPlayerStats(
          id: team.id,
          name: team.name,
          logo: team.logo,
          stats: stat,
        ),
      );
    }

    if (result.isEmpty) {
      return result;
    }

    result.sort((a, b) => a.name.compareTo(b.name));

    final homeIndex = result.indexWhere(
      (team) => team.id == widget.game.homeTeam.id,
    );
    if (homeIndex != -1) {
      _selectedIndex = homeIndex;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    if (_teams.isEmpty) {
      return const _EmptyPlayerStats();
    }

    final theme = Theme.of(context);
    final selectedTeam = _teams[_selectedIndex];
    final groups = selectedTeam.stats.groups;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Player Statistics',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SegmentedButton<int>(
                        segments: [
                          for (var i = 0; i < _teams.length; i++)
                            ButtonSegment(
                              value: i,
                              icon: CircleAvatar(
                                radius: 12,
                                backgroundImage: _teams[i].logo.isNotEmpty
                                    ? NetworkImage(_teams[i].logo)
                                    : null,
                                child: _teams[i].logo.isEmpty
                                    ? Text(
                                        _teams[i].name.characters.first
                                            .toUpperCase(),
                                        style: theme.textTheme.bodySmall,
                                      )
                                    : null,
                              ),
                              label: Text(_teams[i].name),
                            ),
                        ],
                        selected: {_selectedIndex},
                        showSelectedIcon: false,
                        onSelectionChanged: (selection) {
                          if (selection.isNotEmpty) {
                            setState(() {
                              _selectedIndex = selection.first;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundImage: selectedTeam.logo.isNotEmpty
                        ? NetworkImage(selectedTeam.logo)
                        : null,
                    child: selectedTeam.logo.isEmpty
                        ? Text(
                            selectedTeam.name.characters.first.toUpperCase(),
                            style: theme.textTheme.titleMedium,
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${selectedTeam.name} skill groups',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => widget.onTeamTap(selectedTeam.id),
                    icon: const Icon(Icons.info_outline, size: 16),
                    label: const Text('Team info'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (groups.isEmpty)
                const _EmptyPlayerStats()
              else
                Column(
                  children: groups
                      .map(
                        (group) => _PlayerStatsGroup(
                          group: group,
                          teamId: selectedTeam.id,
                          expanded:
                              _expandedGroups[selectedTeam.id]?.contains(
                                group.name,
                              ) ??
                              false,
                          onToggle: (expanded) {
                            setState(() {
                              final set = _expandedGroups.putIfAbsent(
                                selectedTeam.id,
                                () => <String>{},
                              );
                              if (expanded) {
                                set.add(group.name);
                              } else {
                                set.remove(group.name);
                              }
                            });
                          },
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamPlayerStats {
  const _TeamPlayerStats({
    required this.id,
    required this.name,
    required this.logo,
    required this.stats,
  });

  final int id;
  final String name;
  final String logo;
  final GamePlayerStats stats;
}

class _PlayerStatsGroup extends StatelessWidget {
  const _PlayerStatsGroup({
    required this.group,
    required this.teamId,
    required this.expanded,
    required this.onToggle,
  });

  final GamePlayerStatsGroup group;
  final int teamId;
  final bool expanded;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ExpansionTile(
        key: PageStorageKey('$teamId-${group.name}'),
        expandedAlignment: Alignment.topLeft,
        initiallyExpanded: expanded,
        onExpansionChanged: onToggle,
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        title: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Text(
                  group.name,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${group.players.length} players',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        children: group.players
            .map((entry) => _PlayerStatsEntry(entry: entry))
            .toList(),
      ),
    );
  }
}

class _PlayerStatsEntry extends StatelessWidget {
  const _PlayerStatsEntry({required this.entry});

  final GamePlayerStatsEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(left: 4, right: 4, bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.surfaceVariant.withOpacity(0.35),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (entry.player.image != null &&
                      entry.player.image!.isNotEmpty)
                    CircleAvatar(
                      radius: 18,
                      backgroundImage: NetworkImage(entry.player.image!),
                    )
                  else
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: colorScheme.primary.withOpacity(0.15),
                      child: Text(
                        entry.player.name.characters.first.toUpperCase(),
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      entry.player.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (entry.statistics.isNotEmpty)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        child: Text(
                          '${entry.statistics.length} stats',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: entry.statistics
                    .map(
                      (stat) => _PlayerStatBadge(
                        label: _formatTitle(stat.name),
                        value: stat.value?.toString() ?? '-',
                        color: colorScheme,
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTitle(String key) {
    return key
        .replaceAll('_', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }
}

class _PlayerStatBadge extends StatelessWidget {
  const _PlayerStatBadge({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final ColorScheme color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.outline.withOpacity(0.4)),
        color: color.surface.withOpacity(0.9),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: color.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPlayerStats extends StatelessWidget {
  const _EmptyPlayerStats();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text('No player statistics available for this game.'),
    );
  }
}

class _TeamInfoSheet extends ConsumerWidget {
  const _TeamInfoSheet({required this.teamId});

  final int teamId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final asyncTeam = ref.watch(teamByIdProvider(teamId));

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: asyncTeam.when(
          data: (team) {
            if (team == null) {
              return const SizedBox(
                height: 120,
                child: Center(child: Text('Team information unavailable.')),
              );
            }

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundImage: team.logo.isNotEmpty
                              ? NetworkImage(team.logo)
                              : null,
                          child: team.logo.isEmpty
                              ? Text(
                                  team.nickname.isNotEmpty
                                      ? team.nickname.characters.first
                                            .toUpperCase()
                                      : team.name.characters.first
                                            .toUpperCase(),
                                )
                              : null,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          team.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (team.nickname.isNotEmpty &&
                            team.nickname.toLowerCase() !=
                                team.name.toLowerCase())
                          Text(
                            team.nickname,
                            style: theme.textTheme.bodyMedium,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _TeamInfoRow(
                    label: 'City',
                    value: team.city.isNotEmpty ? team.city : '-',
                  ),
                  _TeamInfoRow(
                    label: 'Conference',
                    value: team.conference.isNotEmpty ? team.conference : '-',
                  ),
                  _TeamInfoRow(
                    label: 'Division',
                    value: team.division.isNotEmpty ? team.division : '-',
                  ),
                  _TeamInfoRow(
                    label: 'Established',
                    value: team.established?.toString() ?? '-',
                  ),
                  _TeamInfoRow(
                    label: 'Head Coach',
                    value: team.headCoach ?? '-',
                  ),
                  if (team.stadium != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Stadium',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _TeamInfoRow(label: 'Name', value: team.stadium!.name),
                    _TeamInfoRow(
                      label: 'Location',
                      value:
                          '${team.stadium!.city}${team.stadium!.state.isNotEmpty ? ', ${team.stadium!.state}' : ''}',
                    ),
                    _TeamInfoRow(
                      label: 'Capacity',
                      value: team.stadium!.capacity > 0
                          ? team.stadium!.capacity.toString()
                          : '-',
                    ),
                    _TeamInfoRow(
                      label: 'Surface',
                      value: team.stadium!.surface ?? '-',
                    ),
                  ],
                ],
              ),
            );
          },
          loading: () => const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, stackTrace) => SizedBox(
            height: 120,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Unable to load team details.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TeamInfoRow extends StatelessWidget {
  const _TeamInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : '-',
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
