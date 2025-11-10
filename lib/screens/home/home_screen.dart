import 'dart:async';
import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../providers/nfl_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_gradients.dart';
import '../../models/game.dart';
import '../../widgets/game_card.dart';
import '../games/game_detail_screen.dart';
import '../standings/standings_screen.dart';
import '../favorites/favorite_games_screen.dart';
import '../settings/notifications_screen.dart';
import '../../services/ad_helper.dart';
import '../../widgets/native_ad_tile.dart';

final selectedDateProvider = StateProvider.autoDispose<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

enum ScheduleFilter { all, live, upcoming, completed }

final scheduleFilterProvider = StateProvider<ScheduleFilter>(
  (ref) => ScheduleFilter.all,
);

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, this.apiKeyMissing = false});

  static const String routeName = '/home';

  final bool apiKeyMissing;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  BannerAd? _bannerAd;
  bool _isBannerAdReady = false;

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _isBannerAdReady = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          setState(() {
            _isBannerAdReady = false;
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
    final theme = Theme.of(context);
    final selectedDate = ref.watch(selectedDateProvider);
    final normalizedDate = _normalizeDate(selectedDate);
    final formattedDate = DateFormat('yyyy-MM-dd').format(normalizedDate);
    final selectedFilter = ref.watch(scheduleFilterProvider);
    final favoriteIds = ref.watch(favoriteGameIdsProvider);

    final request = ScheduleRequest(season: null, date: formattedDate);
    final asyncGames = ref.watch(scheduleProvider(request));
    final notificationsEnabledAsync = ref.watch(notificationsEnabledProvider);
    final notificationsEnabled = notificationsEnabledAsync.maybeWhen(
      data: (value) => value,
      orElse: () => false,
    );

    final quickSelections = _quickSelections();

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 82,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('NFL Game Center', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Schedules • Matchups • Broadcast info',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.star_outline_rounded),
            onPressed: () {
              Navigator.of(context).pushNamed(FavoriteGamesScreen.routeName);
            },
            tooltip: 'Favorites',
          ),
          IconButton(
            icon: const Icon(Icons.leaderboard_outlined),
            onPressed: () {
              Navigator.of(context).pushNamed(StandingsScreen.routeName);
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () {
              Navigator.of(context).pushNamed(NotificationsScreen.routeName);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (widget.apiKeyMissing)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: const _ApiKeyBanner(),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(scheduleProvider(request));
              },
              child: asyncGames.when(
                data: (games) {
                  if (games.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 80),
                      children: [
                        _HeroBanner(
                          selectedDate: normalizedDate,
                          quickSelections: quickSelections,
                          onQuickSelect: (date) =>
                              _updateSelectedDate(ref, date),
                          onOpenPicker: () =>
                              _pickDate(context, ref, normalizedDate),
                        ),
                        const SizedBox(height: 20),
                        _ScheduleSnapshot(
                          selectedDate: normalizedDate,
                          totalGames: 0,
                          notificationsEnabled: notificationsEnabled,
                        ),
                        const SizedBox(height: 16),
                        _EmptyState(
                          message:
                              'No scheduled matchups for ${DateFormat.yMMMMd().format(normalizedDate)}.',
                        ),
                      ],
                    );
                  }

                  if (notificationsEnabled) {
                    final notificationService = ref.read(
                      notificationServiceProvider,
                    );
                    unawaited(
                      notificationService.scheduleGameNotifications(games),
                    );
                    unawaited(notificationService.scheduleDailyDigest());
                  }

                  final sortedGames = games.toList()
                    ..sort((a, b) => a.date.compareTo(b.date));
                  final liveCount = sortedGames
                      .where(
                        (game) =>
                            game.status == GameStatus.inProgress ||
                            game.status == GameStatus.halftime,
                      )
                      .length;
                  final upcomingCount = sortedGames
                      .where(
                        (game) =>
                            game.status == GameStatus.scheduled ||
                            game.status == GameStatus.postponed ||
                            game.status == GameStatus.cancelled,
                      )
                      .length;
                  final completedCount = sortedGames
                      .where((game) => game.status == GameStatus.finalScore)
                      .length;

                  final filteredGames = sortedGames
                      .where((game) => _matchesFilter(game, selectedFilter))
                      .toList();
                  final groupedGames = _groupGamesByWindow(filteredGames);

                  final children = <Widget>[
                    _HeroBanner(
                      selectedDate: normalizedDate,
                      quickSelections: quickSelections,
                      onQuickSelect: (date) => _updateSelectedDate(ref, date),
                      onOpenPicker: () =>
                          _pickDate(context, ref, normalizedDate),
                    ),
                    const SizedBox(height: 16),
                    _ScheduleSnapshot(
                      selectedDate: normalizedDate,
                      totalGames: sortedGames.length,
                      notificationsEnabled: notificationsEnabled,
                    ),
                    const SizedBox(height: 16),
                    _ScheduleHighlights(
                      totalGames: sortedGames.length,
                      liveCount: liveCount,
                      upcomingCount: upcomingCount,
                      completedCount: completedCount,
                    ),
                    const SizedBox(height: 16),
                    _ScheduleFilterBar(
                      selected: selectedFilter,
                      totalCount: sortedGames.length,
                      liveCount: liveCount,
                      upcomingCount: upcomingCount,
                      completedCount: completedCount,
                      onSelected: (filter) => _setScheduleFilter(ref, filter),
                    ),
                    const SizedBox(height: 16),
                  ];

                  if (filteredGames.isEmpty) {
                    children.add(
                      _FilteredEmptyState(
                        filterLabel: _filterLabel(selectedFilter),
                        description: _filterDescription(selectedFilter),
                      ),
                    );
                  } else {
                    children
                      ..add(const NativeAdTile())
                      ..add(const SizedBox(height: 16));

                    final groupedEntries = groupedGames.entries.toList();
                    for (var i = 0; i < groupedEntries.length; i++) {
                      final entry = groupedEntries[i];
                      children
                        ..add(_SectionHeader(title: entry.key))
                        ..add(const SizedBox(height: 8));
                      for (final game in entry.value) {
                        children.add(
                          GameCard(
                            game: game,
                            onTap: () {
                              Navigator.of(context).pushNamed(
                                GameDetailScreen.routeName,
                                arguments: GameDetailArgs(game: game),
                              );
                            },
                            isFavorite: favoriteIds.contains(game.id),
                            onFavoriteToggle: () => ref
                                .read(favoriteGamesProvider.notifier)
                                .toggle(game),
                          ),
                        );
                      }
                      if (i != groupedEntries.length - 1) {
                        children.add(const SizedBox(height: 12));
                      }
                    }
                  }

                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                    children: children,
                  );
                },
                loading: () => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 80),
                  children: [
                    _HeroBanner(
                      selectedDate: normalizedDate,
                      quickSelections: quickSelections,
                      onQuickSelect: (date) => _updateSelectedDate(ref, date),
                      onOpenPicker: () =>
                          _pickDate(context, ref, normalizedDate),
                    ),
                    const SizedBox(height: 24),
                    const SizedBox(
                      height: 160,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ],
                ),
                error: (error, stackTrace) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 80),
                  children: [
                    _HeroBanner(
                      selectedDate: normalizedDate,
                      quickSelections: quickSelections,
                      onQuickSelect: (date) => _updateSelectedDate(ref, date),
                      onOpenPicker: () =>
                          _pickDate(context, ref, normalizedDate),
                    ),
                    const SizedBox(height: 16),
                    _ErrorState(
                      message: 'Unable to load games',
                      error: error,
                      onRetry: () => ref.refresh(scheduleProvider(request)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_isBannerAdReady && _bannerAd != null)
            SizedBox(
              height: _bannerAd!.size.height.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            ),
        ],
      ),
    );
  }

  Future<void> _pickDate(
    BuildContext context,
    WidgetRef ref,
    DateTime currentDate,
  ) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );

    if (picked != null) {
      final normalizedPicked = _normalizeDate(picked);
      if (!_isSameDay(normalizedPicked, currentDate)) {
        _updateSelectedDate(ref, normalizedPicked);
      }
    }
  }

  void _updateSelectedDate(WidgetRef ref, DateTime date) {
    ref.read(selectedDateProvider.notifier).state = _normalizeDate(date);
  }

  void _setScheduleFilter(WidgetRef ref, ScheduleFilter filter) {
    ref.read(scheduleFilterProvider.notifier).state = filter;
  }

  List<_QuickDateSelection> _quickSelections() {
    final today = _normalizeDate(DateTime.now());
    final tomorrow = _normalizeDate(today.add(const Duration(days: 1)));
    final nextSunday = _nextNflSunday(today);

    return [
      _QuickDateSelection(
        label: 'Today',
        icon: Icons.calendar_today_outlined,
        date: today,
      ),
      _QuickDateSelection(
        label: 'Tomorrow',
        icon: Icons.calendar_view_day_outlined,
        date: tomorrow,
      ),
      _QuickDateSelection(
        label: 'Sunday Kickoff',
        icon: Icons.sports_football_outlined,
        date: nextSunday,
        description: 'Next full slate',
      ),
    ];
  }

  DateTime _normalizeDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  DateTime _nextNflSunday(DateTime from) {
    var candidate = from;
    while (candidate.weekday != DateTime.sunday) {
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }

  bool _matchesFilter(Game game, ScheduleFilter filter) {
    switch (filter) {
      case ScheduleFilter.all:
        return true;
      case ScheduleFilter.live:
        return game.status == GameStatus.inProgress ||
            game.status == GameStatus.halftime;
      case ScheduleFilter.upcoming:
        return game.status == GameStatus.scheduled ||
            game.status == GameStatus.postponed ||
            game.status == GameStatus.cancelled;
      case ScheduleFilter.completed:
        return game.status == GameStatus.finalScore;
    }
  }

  Map<String, List<Game>> _groupGamesByWindow(List<Game> games) {
    final grouped = LinkedHashMap<String, List<Game>>();
    for (final game in games) {
      final label = _windowLabel(game.date);
      grouped.putIfAbsent(label, () => []).add(game);
    }
    return grouped;
  }

  String _windowLabel(DateTime date) {
    final hour = date.hour;
    if (hour < 14) {
      return 'Early Kickoff';
    }
    if (hour < 18) {
      return 'Late Window';
    }
    if (hour < 21) {
      return 'Primetime Spotlight';
    }
    return 'Late Night Matchups';
  }

  String _filterLabel(ScheduleFilter filter) {
    switch (filter) {
      case ScheduleFilter.all:
        return 'All games';
      case ScheduleFilter.live:
        return 'Live action';
      case ScheduleFilter.upcoming:
        return 'Upcoming slate';
      case ScheduleFilter.completed:
        return 'Completed games';
    }
  }

  String _filterDescription(ScheduleFilter filter) {
    switch (filter) {
      case ScheduleFilter.all:
        return 'Every game for the selected date will appear here.';
      case ScheduleFilter.live:
        return 'No live matchups right now. Check back soon or switch filters.';
      case ScheduleFilter.upcoming:
        return 'No future kickoffs scheduled for this date.';
      case ScheduleFilter.completed:
        return 'No completed games logged yet for this slate.';
    }
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.selectedDate,
    required this.quickSelections,
    required this.onQuickSelect,
    required this.onOpenPicker,
  });

  final DateTime selectedDate;
  final List<_QuickDateSelection> quickSelections;
  final ValueChanged<DateTime> onQuickSelect;
  final VoidCallback onOpenPicker;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Container(
        decoration: BoxDecoration(
          gradient: AppGradients.primary,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withOpacity(0.25),
              blurRadius: 28,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  height: 48,
                  width: 48,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppGradients.accent,
                  ),
                  child: const Icon(
                    Icons.sports_football,
                    color: AppColors.charcoal,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Weekly snapshot',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              DateFormat('EEEE, MMM d').format(selectedDate),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Browse every matchup, venue, and broadcast in one place.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.white.withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: quickSelections.map((selection) {
                final selected = selection.matches(selectedDate);
                final labelStyle = theme.textTheme.labelLarge?.copyWith(
                  color: selected ? AppColors.charcoal : Colors.grey,
                );

                return ChoiceChip(
                  selected: selected,
                  onSelected: (_) => onQuickSelect(selection.date),
                  avatar: Icon(
                    selection.icon,
                    size: 18,
                    color: selected ? AppColors.charcoal : Colors.grey,
                  ),
                  labelPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  side: BorderSide(
                    color: Colors.white.withOpacity(selected ? 0.5 : 0.2),
                  ),
                  backgroundColor: Colors.white.withOpacity(0.12),
                  selectedColor: Colors.white,
                  label: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(selection.label, style: labelStyle),
                      if (selection.description != null)
                        Text(
                          selection.description!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: selected
                                ? AppColors.charcoal.withOpacity(0.75)
                                : Colors.white.withOpacity(0.75),
                          ),
                        ),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onOpenPicker,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.16),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              icon: const Icon(Icons.calendar_month_outlined),
              label: const Text('Pick another date'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickDateSelection {
  const _QuickDateSelection({
    required this.label,
    required this.icon,
    required this.date,
    this.description,
  });

  final String label;
  final IconData icon;
  final DateTime date;
  final String? description;

  bool matches(DateTime other) =>
      other.year == date.year &&
      other.month == date.month &&
      other.day == date.day;
}

class _ApiKeyBanner extends StatelessWidget {
  const _ApiKeyBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: AppColors.redAlert.withOpacity(0.08),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, color: AppColors.redAlert),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'API key missing',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.redAlert,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Provide API_SPORTS_KEY via --dart-define to load live data.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.redAlert.withOpacity(0.85),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduleSnapshot extends StatelessWidget {
  const _ScheduleSnapshot({
    required this.selectedDate,
    required this.totalGames,
    required this.notificationsEnabled,
  });

  final DateTime selectedDate;
  final int totalGames;
  final bool notificationsEnabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dateLabel = DateFormat.yMMMMEEEEd().format(selectedDate);
    final headline = totalGames == 0
        ? 'No matchups found'
        : '$totalGames scheduled matchup${totalGames == 1 ? '' : 's'}';
    final subtitle = totalGames == 0
        ? 'Try another date or pull down to refresh.'
        : 'Tap a card to dive into drives, player stats, and play-by-play.';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dateLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colorScheme.primary.withOpacity(0.1),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Icon(
                    totalGames == 0
                        ? Icons.hourglass_empty_outlined
                        : Icons.sports_football_outlined,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(headline, style: theme.textTheme.titleLarge),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (notificationsEnabled) ...[
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.notifications_active_outlined,
                      size: 18,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Game alerts enabled',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ScheduleHighlights extends StatelessWidget {
  const _ScheduleHighlights({
    required this.totalGames,
    required this.liveCount,
    required this.upcomingCount,
    required this.completedCount,
  });

  final int totalGames;
  final int liveCount;
  final int upcomingCount;
  final int completedCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.outline.withOpacity(0.12)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.analytics_outlined,
                size: 20,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Matchup insights',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _HighlightTile(
                  label: 'Total games',
                  value: totalGames,
                  icon: Icons.calendar_view_month_outlined,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HighlightTile(
                  label: 'Live now',
                  value: liveCount,
                  icon: Icons.bolt_outlined,
                  color: AppColors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _HighlightTile(
                  label: 'Upcoming',
                  value: upcomingCount,
                  icon: Icons.upcoming_outlined,
                  color: colorScheme.tertiary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HighlightTile(
                  label: 'Final',
                  value: completedCount,
                  icon: Icons.check_circle_outline,
                  color: AppColors.greenWin,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HighlightTile extends StatelessWidget {
  const _HighlightTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 18),
          Text(
            '$value',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: color.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: double.infinity,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.primary.withOpacity(0.12),
                ),
                padding: const EdgeInsets.all(16),
                child: Icon(
                  Icons.calendar_today_outlined,
                  size: 32,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.message,
    required this.error,
    required this.onRetry,
  });

  final String message;
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: double.infinity,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.error.withOpacity(0.12),
                ),
                padding: const EdgeInsets.all(16),
                child: Icon(
                  Icons.error_outline,
                  size: 32,
                  color: theme.colorScheme.error,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                message,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Try again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScheduleFilterBar extends StatelessWidget {
  const _ScheduleFilterBar({
    required this.selected,
    required this.totalCount,
    required this.liveCount,
    required this.upcomingCount,
    required this.completedCount,
    required this.onSelected,
  });

  final ScheduleFilter selected;
  final int totalCount;
  final int liveCount;
  final int upcomingCount;
  final int completedCount;
  final ValueChanged<ScheduleFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final segments = [
      ButtonSegment(
        value: ScheduleFilter.all,
        icon: const Icon(Icons.view_day_outlined),
        label: Text('All ($totalCount)'),
      ),
      ButtonSegment(
        value: ScheduleFilter.live,
        icon: const Icon(Icons.wifi_tethering_outlined),
        label: Text('Live ($liveCount)'),
      ),
      ButtonSegment(
        value: ScheduleFilter.upcoming,
        icon: const Icon(Icons.calendar_month_outlined),
        label: Text('Upcoming ($upcomingCount)'),
      ),
      ButtonSegment(
        value: ScheduleFilter.completed,
        icon: const Icon(Icons.check_circle_outline),
        label: Text('Final ($completedCount)'),
      ),
    ];

    return Card(
      elevation: 0,
      color: theme.colorScheme.surface.withOpacity(0.9),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: SegmentedButton<ScheduleFilter>(
          segments: segments,
          selected: {selected},
          showSelectedIcon: false,
          style: ButtonStyle(
            visualDensity: VisualDensity.comfortable,
            textStyle: MaterialStateProperty.all(
              theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          onSelectionChanged: (selection) {
            if (selection.isNotEmpty) {
              onSelected(selection.first);
            }
          },
        ),
      ),
    );
  }
}

class _FilteredEmptyState extends StatelessWidget {
  const _FilteredEmptyState({
    required this.filterLabel,
    required this.description,
  });

  final String filterLabel;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.primary.withOpacity(0.12),
              ),
              padding: const EdgeInsets.all(16),
              child: Icon(
                Icons.search_off_outlined,
                size: 32,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              filterLabel,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              description,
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 24,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
