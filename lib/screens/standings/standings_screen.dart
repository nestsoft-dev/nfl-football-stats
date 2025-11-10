import 'package:characters/characters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/standing.dart';
import '../../providers/nfl_providers.dart';

class StandingsScreen extends ConsumerStatefulWidget {
  const StandingsScreen({super.key});

  static const routeName = '/standings';

  @override
  ConsumerState<StandingsScreen> createState() => _StandingsScreenState();
}

class _StandingsScreenState extends ConsumerState<StandingsScreen> {
  late int _selectedSeason;
  String _conferenceFilter = 'All';

  @override
  void initState() {
    super.initState();
    _selectedSeason = DateTime.now().year;
  }

  @override
  Widget build(BuildContext context) {
    final asyncStandings = ref.watch(standingsProvider(_selectedSeason));

    return Scaffold(
      appBar: AppBar(title: const Text('Standings')),
      body: asyncStandings.when(
        data: (standings) {
          if (standings.isEmpty) {
            return const Center(child: Text('No standings data available.'));
          }

          final grouped = _groupStandings(standings);
          final filteredEntries =
              grouped.entries
                  .where(
                    (entry) =>
                        _conferenceFilter == 'All' ||
                        entry.key.toLowerCase() ==
                            _conferenceFilter.toLowerCase(),
                  )
                  .toList()
                ..sort((a, b) => a.key.compareTo(b.key));

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(standingsProvider(_selectedSeason));
              await Future<void>.delayed(const Duration(milliseconds: 300));
            },
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _StandingsHeader(
                    selectedSeason: _selectedSeason,
                    onSeasonChanged: (season) {
                      setState(() => _selectedSeason = season);
                      ref.invalidate(standingsProvider(season));
                    },
                    seasonOptions: _seasonOptions(),
                    conferenceFilter: _conferenceFilter,
                    onConferenceFilterChanged: (value) {
                      setState(() => _conferenceFilter = value);
                    },
                  ),
                ),
                const SizedBox(height: 12),
                if (filteredEntries.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _FilteredEmptyState(conference: _conferenceFilter),
                  )
                else
                  ...filteredEntries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: _ConferenceSection(
                        conferenceName: entry.key,
                        divisions: entry.value,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _ErrorView(
          error: error,
          onRetry: () => ref.refresh(standingsProvider(_selectedSeason)),
        ),
      ),
    );
  }

  Map<String, Map<String, List<Standing>>> _groupStandings(
    List<Standing> standings,
  ) {
    final Map<String, Map<String, List<Standing>>> result = {};
    for (final item in standings) {
      final conf = item.conference.isNotEmpty ? item.conference : 'League';
      final div = item.division.isNotEmpty ? item.division : 'Overall';
      result.putIfAbsent(conf, () => {});
      result[conf]!.putIfAbsent(div, () => []);
      result[conf]![div]!.add(item);
    }

    for (final divisions in result.values) {
      for (final list in divisions.values) {
        list.sort((a, b) {
          final posA = _standingRank(a);
          final posB = _standingRank(b);
          if (posA != null && posB != null) {
            return posA.compareTo(posB);
          }
          return b.stats.winPercentage.compareTo(a.stats.winPercentage);
        });
      }
    }
    return result;
  }

  List<int> _seasonOptions() {
    final current = DateTime.now().year;
    return List.generate(5, (index) => current - index);
  }

  int? _standingRank(Standing standing) {
    final int? pos = standing.position;
    if (pos != null && pos > 0) {
      return pos;
    }
    if (standing.stats.divisionRank != null &&
        standing.stats.divisionRank! > 0) {
      return standing.stats.divisionRank;
    }
    if (standing.stats.conferenceRank != null &&
        standing.stats.conferenceRank! > 0) {
      return standing.stats.conferenceRank;
    }
    return null;
  }
}

class _StandingsHeader extends StatelessWidget {
  const _StandingsHeader({
    required this.selectedSeason,
    required this.onSeasonChanged,
    required this.seasonOptions,
    required this.conferenceFilter,
    required this.onConferenceFilterChanged,
  });

  final int selectedSeason;
  final ValueChanged<int> onSeasonChanged;
  final List<int> seasonOptions;
  final String conferenceFilter;
  final ValueChanged<String> onConferenceFilterChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.primary.withOpacity(0.95),
            colorScheme.primary.withOpacity(0.75),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withOpacity(0.25),
            blurRadius: 28,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorScheme.onPrimary,
                ),
                child: Icon(
                  Icons.emoji_events_outlined,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'League Standings',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: colorScheme.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Track playoff positioning, form trends, and head-to-head records for the ${selectedSeason.toString()} season.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onPrimary.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Season',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onPrimary.withOpacity(0.85),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.onPrimary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: selectedSeason,
                      borderRadius: BorderRadius.circular(16),
                      dropdownColor: colorScheme.surface,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      iconEnabledColor: colorScheme.onPrimary,
                      items: seasonOptions
                          .map(
                            (season) => DropdownMenuItem<int>(
                              value: season,
                              child: Text('Season $season'),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          onSeasonChanged(value);
                        }
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Conference filter',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onPrimary.withOpacity(0.85),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['All', 'AFC', 'NFC'].map((filter) {
                  final selected = conferenceFilter == filter;
                  return ChoiceChip(
                    iconTheme: IconThemeData(
                      color: selected ? colorScheme.primary : Colors.grey,
                    ),
                    label: Text(filter),
                    selected: selected,
                    labelStyle: theme.textTheme.labelLarge?.copyWith(
                      color: selected ? colorScheme.primary : Colors.grey,
                      fontWeight: FontWeight.w600,
                    ),
                    backgroundColor: colorScheme.onPrimary.withOpacity(0.1),
                    selectedColor: colorScheme.onPrimary,
                    onSelected: (_) => onConferenceFilterChanged(filter),
                  );
                }).toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ConferenceSection extends StatelessWidget {
  const _ConferenceSection({
    required this.conferenceName,
    required this.divisions,
  });

  final String conferenceName;
  final Map<String, List<Standing>> divisions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final divisionEntries = divisions.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    final totalTeams = divisionEntries.fold<int>(
      0,
      (sum, entry) => sum + entry.value.length,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.sports_football_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        conferenceName,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$totalTeams franchises • ${divisionEntries.length} divisions',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...divisionEntries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _DivisionStandingsCard(
                  divisionName: entry.key,
                  standings: entry.value,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DivisionStandingsCard extends StatelessWidget {
  const _DivisionStandingsCard({
    required this.divisionName,
    required this.standings,
  });

  final String divisionName;
  final List<Standing> standings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ordered = standings.toList()
      ..sort((a, b) => _ranking(a).compareTo(_ranking(b)));

    final Standing? topSeed = ordered.isEmpty ? null : ordered.first;
    final avgWinPct = ordered.isEmpty
        ? 0.0
        : ordered
                  .map((standing) => standing.stats.winPercentage)
                  .reduce((a, b) => a + b) /
              ordered.length;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.35),
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      divisionName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Average win %: ${avgWinPct.toStringAsFixed(3)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (topSeed != null)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.leaderboard_outlined,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Top seed: ${_teamName(topSeed)}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          ...ordered.asMap().entries.map((entry) {
            final index = entry.key;
            final standing = entry.value;
            final highlight = index == 0;
            final rank = _ranking(standing);
            final diff =
                standing.points.difference ??
                (standing.points.forPoints - standing.points.againstPoints);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                decoration: BoxDecoration(
                  color: highlight
                      ? theme.colorScheme.primary.withOpacity(0.12)
                      : theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: theme.colorScheme.outline.withOpacity(
                      highlight ? 0.0 : 0.2,
                    ),
                  ),
                  boxShadow: highlight
                      ? [
                          BoxShadow(
                            color: theme.colorScheme.primary.withOpacity(0.2),
                            blurRadius: 18,
                            offset: const Offset(0, 10),
                          ),
                        ]
                      : null,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _RankBadge(
                          rank: rank,
                          highlight: highlight,
                          colorScheme: theme.colorScheme,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _TeamCell(
                            name: _teamName(standing),
                            logo: standing.team.logo,
                          ),
                        ),
                        const SizedBox(width: 12),
                        _MetricChip(
                          label: 'Win %',
                          value: standing.stats.winPercentage.toStringAsFixed(
                            3,
                          ),
                          color: theme.colorScheme,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        _MetricChip(
                          label: 'Record',
                          value:
                              '${standing.stats.wins}-${standing.stats.losses}-${standing.stats.ties}',
                          color: theme.colorScheme,
                        ),
                        _MetricChip(
                          label: 'PF',
                          value: standing.points.forPoints.toString(),
                          color: theme.colorScheme,
                        ),
                        _MetricChip(
                          label: 'PA',
                          value: standing.points.againstPoints.toString(),
                          color: theme.colorScheme,
                        ),
                        _MetricChip(
                          label: 'Diff',
                          value: diff > 0 ? '+$diff' : diff.toString(),
                          color: theme.colorScheme,
                        ),
                        _MetricChip(
                          label: 'Home',
                          value: standing.records.home ?? '-',
                          color: theme.colorScheme,
                        ),
                        _MetricChip(
                          label: 'Away',
                          value: standing.records.road ?? '-',
                          color: theme.colorScheme,
                        ),
                        _MetricChip(
                          label: 'Conf',
                          value: standing.records.conference ?? '-',
                          color: theme.colorScheme,
                        ),
                        _MetricChip(
                          label: 'Div',
                          value: standing.records.division ?? '-',
                          color: theme.colorScheme,
                        ),
                        _MetricChip(
                          label: 'Streak',
                          value: standing.stats.streak,
                          color: theme.colorScheme,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  int _ranking(Standing standing) {
    final int? pos = standing.position;
    if (pos != null && pos > 0) {
      return pos;
    }
    if (standing.stats.divisionRank != null &&
        standing.stats.divisionRank! > 0) {
      return standing.stats.divisionRank!;
    }
    if (standing.stats.conferenceRank != null &&
        standing.stats.conferenceRank! > 0) {
      return standing.stats.conferenceRank!;
    }
    return standings.indexOf(standing) + 1;
  }

  String _teamName(Standing standing) => standing.team.nickname.isNotEmpty
      ? standing.team.nickname
      : standing.team.name;
}

class _RankBadge extends StatelessWidget {
  const _RankBadge({
    required this.rank,
    required this.highlight,
    required this.colorScheme,
  });

  final int rank;
  final bool highlight;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final textColor = highlight ? colorScheme.primary : colorScheme.onSurface;

    return Container(
      height: 34,
      width: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: highlight
            ? colorScheme.onPrimary
            : colorScheme.surface.withOpacity(0.9),
        border: Border.all(color: textColor.withOpacity(0.3)),
      ),
      alignment: Alignment.center,
      child: Text(
        rank.toString(),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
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
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.outline.withOpacity(0.4)),
        color: color.surface,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: color.onSurfaceVariant,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilteredEmptyState extends StatelessWidget {
  const _FilteredEmptyState({required this.conference});

  final String conference;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_outlined,
              size: 32,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'No results for $conference conference',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Try switching filters or choose a different season.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _TeamCell extends StatelessWidget {
  const _TeamCell({required this.name, required this.logo});

  final String name;
  final String logo;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (logo.isNotEmpty)
          CircleAvatar(
            backgroundImage: NetworkImage(logo),
            radius: 14,
            backgroundColor: Colors.transparent,
          )
        else
          CircleAvatar(
            radius: 14,
            child: Text(name.characters.first.toUpperCase()),
          ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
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
            Text(
              'Unable to load standings.',
              style: theme.textTheme.titleMedium,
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
      ),
    );
  }
}
