import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/team.dart';
import '../../providers/nfl_providers.dart';
import '../home/home_screen.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  static const String routeName = '/onboarding';

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<_OnboardingPage> _pages = const [
    _OnboardingPage(
      icon: Icons.sports_football_outlined,
      title: 'Follow Every Snap',
      description:
          'Live game tracking, real-time scores, and key moments at a glance.',
    ),
    _OnboardingPage(
      icon: Icons.groups_outlined,
      title: 'Know The Rosters',
      description:
          'Dive into player profiles, depth charts, and trending performances.',
    ),
    _OnboardingPage(
      icon: Icons.emoji_events_outlined,
      title: 'Master The Standings',
      description:
          'Monitor conference races and playoff positioning with daily updates.',
    ),
  ];

  String? _selectedConference;
  final Set<int> _selectedTeamIds = <int>{};
  final Map<int, String> _teamConferenceLookup = {
    ..._fallbackTeamConferenceMap,
  };
  bool _enableNotifications = true;
  bool _loadingPreferences = true;

  @override
  void initState() {
    super.initState();
    _loadExistingPreferences();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadExistingPreferences() async {
    final settings = ref.read(settingsServiceProvider);
    final notifications = await settings.notificationsEnabled();
    final conference = await settings.preferredConference();
    final teams = await settings.preferredTeamIds();
    if (!mounted) return;
    setState(() {
      _enableNotifications = notifications;
      _selectedConference = conference?.isEmpty ?? true ? null : conference;
      _selectedTeamIds
        ..clear()
        ..addAll(teams);
      _loadingPreferences = false;
    });
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
    });
  }

  Future<void> _completeOnboarding() async {
    final settings = ref.read(settingsServiceProvider);
    await settings.setNotificationsEnabled(value: _enableNotifications);
    await settings.setPreferredConference(conference: _selectedConference);
    await settings.setPreferredTeamIds(
      teamIds: _selectedTeamIds.toList(growable: false),
    );
    await settings.setCompletedOnboarding(value: true);
    if (_enableNotifications) {
      final notificationService = ref.read(notificationServiceProvider);
      await notificationService.scheduleDailyDigest();
    }
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushReplacementNamed(HomeScreen.routeName);
  }

  void _toggleConference(String conference) {
    setState(() {
      if (_selectedConference == conference) {
        _selectedConference = null;
      } else {
        _selectedConference = conference;
        // Remove teams that no longer match the conference filter.
        if (_selectedConference != null) {
          _selectedTeamIds.removeWhere(
            (id) =>
                _teamConferenceLookup[id]?.toLowerCase() !=
                _selectedConference!.toLowerCase(),
          );
        }
      }
    });
  }

  void _toggleTeam(_TeamOption team) {
    setState(() {
      _teamConferenceLookup[team.id] = team.conference;
      if (_selectedTeamIds.contains(team.id)) {
        _selectedTeamIds.remove(team.id);
      } else {
        if (_selectedTeamIds.length >= 5) {
          _selectedTeamIds.remove(_selectedTeamIds.first);
        }
        _selectedTeamIds.add(team.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final teamsAsync = ref.watch(teamsProvider);

    if (_loadingPreferences) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final totalPages = _pages.length + 1; // +1 for preferences page

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.colorScheme.primary.withOpacity(0.12),
              theme.scaffoldBackgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'NFL Stats',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _completeOnboarding,
                      child: const Text('Skip'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: totalPages,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    if (index < _pages.length) {
                      final page = _pages[index];
                      return _OnboardingSlide(page: page);
                    }
                    return _PreferencesSlide(
                      selectedConference: _selectedConference,
                      onConferenceChanged: _toggleConference,
                      selectedTeamIds: _selectedTeamIds,
                      onTeamToggle: _toggleTeam,
                      notificationsEnabled: _enableNotifications,
                      onNotificationsChanged: (value) {
                        setState(() => _enableNotifications = value);
                      },
                      teamsAsync: teamsAsync,
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              _PageIndicator(itemCount: totalPages, currentIndex: _currentPage),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      if (_currentPage == totalPages - 1) {
                        _completeOnboarding();
                      } else {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeInOutCubic,
                        );
                      }
                    },
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      _currentPage == totalPages - 1
                          ? 'Save & Continue'
                          : 'Next',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.page});

  final _OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 96,
            width: 96,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.primary.withOpacity(0.6),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(page.icon, size: 48, color: Colors.white),
          ),
          const SizedBox(height: 32),
          Text(
            page.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            page.description,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreferencesSlide extends StatelessWidget {
  const _PreferencesSlide({
    required this.selectedConference,
    required this.onConferenceChanged,
    required this.selectedTeamIds,
    required this.onTeamToggle,
    required this.notificationsEnabled,
    required this.onNotificationsChanged,
    required this.teamsAsync,
  });

  final String? selectedConference;
  final ValueChanged<String> onConferenceChanged;
  final Set<int> selectedTeamIds;
  final ValueChanged<_TeamOption> onTeamToggle;
  final bool notificationsEnabled;
  final ValueChanged<bool> onNotificationsChanged;
  final AsyncValue<List<Team>> teamsAsync;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final teams = teamsAsync.maybeWhen<List<Team>>(
      data: (teams) => teams,
      orElse: () => const [],
    );

    final displayTeams = _buildDisplayTeams(
      teams: teams,
      conferenceFilter: selectedConference,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary.withOpacity(0.95),
                  colorScheme.primary.withOpacity(0.75),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      height: 44,
                      width: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colorScheme.onPrimary,
                      ),
                      child: Icon(
                        Icons.tune_outlined,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Tailor your experience',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colorScheme.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Choose the conference and teams you follow most. We’ll use these picks to personalize scores, highlights, and alerts.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onPrimary.withOpacity(0.85),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'Preferred conference',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: ['AFC', 'NFC'].map((conference) {
              final selected =
                  selectedConference?.toLowerCase() == conference.toLowerCase();
              return ChoiceChip(
                label: Text(conference),
                selected: selected,
                avatar: Icon(
                  Icons.shield_outlined,
                  size: 18,
                  color: selected
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                labelStyle: theme.textTheme.labelLarge?.copyWith(
                  color: selected ? colorScheme.primary : colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
                backgroundColor: colorScheme.surfaceVariant.withOpacity(0.5),
                selectedColor: colorScheme.primary.withOpacity(0.15),
                onSelected: (_) => onConferenceChanged(conference),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Text(
            'Favorite teams (up to 5)',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          if (teamsAsync.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 12,
              children: displayTeams.map((team) {
                final selected = selectedTeamIds.contains(team.id);
                return ChoiceChip(
                  labelPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  avatar: _TeamLogoAvatar(team: team),
                  label: Text(
                    team.displayName,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: selected
                          ? colorScheme.primary
                          : colorScheme.onSurface,
                    ),
                  ),
                  selected: selected,
                  selectedColor: colorScheme.primary.withOpacity(0.12),
                  backgroundColor: colorScheme.surface,
                  onSelected: (_) => onTeamToggle(team),
                );
              }).toList(),
            ),
          const SizedBox(height: 28),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: colorScheme.surfaceVariant.withOpacity(0.45),
            ),
            child: SwitchListTile.adaptive(
              value: notificationsEnabled,
              onChanged: onNotificationsChanged,
              title: Text(
                'Enable game notifications',
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                'Get alerts before kickoff and when key moments happen.',
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<_TeamOption> _buildDisplayTeams({
    required List<Team> teams,
    required String? conferenceFilter,
  }) {
    if (teams.isEmpty) {
      return _fallbackTeamOptions
          .where(
            (option) =>
                conferenceFilter == null ||
                option.conference.toLowerCase() ==
                    conferenceFilter.toLowerCase(),
          )
          .toList();
    }

    final filtered = teams
        .where(
          (team) =>
              conferenceFilter == null ||
              team.conference.toLowerCase() == conferenceFilter.toLowerCase(),
        )
        .map(
          (team) => _TeamOption(
            id: team.id,
            displayName: team.nickname.isNotEmpty ? team.nickname : team.name,
            conference: team.conference,
            logo: team.logo,
          ),
        )
        .toList();

    if (filtered.isEmpty) {
      return _fallbackTeamOptions
          .where(
            (option) =>
                conferenceFilter == null ||
                option.conference.toLowerCase() ==
                    conferenceFilter.toLowerCase(),
          )
          .toList();
    }

    filtered.sort(
      (a, b) =>
          a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()),
    );
    return filtered.take(12).toList();
  }
}

class _TeamLogoAvatar extends StatelessWidget {
  const _TeamLogoAvatar({required this.team});

  final _TeamOption team;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (team.logo != null && team.logo!.isNotEmpty) {
      return CircleAvatar(
        backgroundImage: NetworkImage(team.logo!),
        backgroundColor: Colors.transparent,
      );
    }
    return CircleAvatar(
      backgroundColor: theme.colorScheme.primary.withOpacity(0.12),
      child: Text(
        team.displayName.substring(0, 1).toUpperCase(),
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.itemCount, required this.currentIndex});

  final int itemCount;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(itemCount, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 6),
          width: isActive ? 18 : 10,
          height: 10,
          decoration: BoxDecoration(
            color: isActive
                ? theme.colorScheme.primary
                : theme.colorScheme.primary.withOpacity(0.25),
            borderRadius: BorderRadius.circular(6),
          ),
        );
      }),
    );
  }
}

class _OnboardingPage {
  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}

class _TeamOption {
  const _TeamOption({
    required this.id,
    required this.displayName,
    required this.conference,
    this.logo,
  });

  final int id;
  final String displayName;
  final String conference;
  final String? logo;
}

const List<_TeamOption> _fallbackTeamOptions = [
  _TeamOption(id: 10001, displayName: 'Bills', conference: 'AFC'),
  _TeamOption(id: 10002, displayName: 'Chiefs', conference: 'AFC'),
  _TeamOption(id: 10003, displayName: 'Ravens', conference: 'AFC'),
  _TeamOption(id: 10004, displayName: 'Dolphins', conference: 'AFC'),
  _TeamOption(id: 20001, displayName: '49ers', conference: 'NFC'),
  _TeamOption(id: 20002, displayName: 'Cowboys', conference: 'NFC'),
  _TeamOption(id: 20003, displayName: 'Packers', conference: 'NFC'),
  _TeamOption(id: 20004, displayName: 'Eagles', conference: 'NFC'),
];

const Map<int, String> _fallbackTeamConferenceMap = {
  10001: 'AFC',
  10002: 'AFC',
  10003: 'AFC',
  10004: 'AFC',
  20001: 'NFC',
  20002: 'NFC',
  20003: 'NFC',
  20004: 'NFC',
};
