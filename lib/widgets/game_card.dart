import 'package:flutter/material.dart';

import '../models/game.dart';
import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';

class GameCard extends StatelessWidget {
  const GameCard({
    super.key,
    required this.game,
    this.onTap,
    this.onHomeTap,
    this.onAwayTap,
    this.onFavoriteToggle,
    this.isFavorite = false,
  });

  final Game game;
  final VoidCallback? onTap;
  final VoidCallback? onHomeTap;
  final VoidCallback? onAwayTap;
  final VoidCallback? onFavoriteToggle;
  final bool isFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusMeta = _statusMeta(game.status, theme);
    final isFinal = game.status == GameStatus.finalScore;
    final isLive = game.status == GameStatus.inProgress;

    final card = Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              children: [
                _StatusBadge(meta: statusMeta),
                const Spacer(),
                Text(
                  _formatGameDate(game.date),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppGradients.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 18,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _TeamScoreTile(
                        teamName: game.awayTeam.nickname,
                        logo: game.awayTeam.logo,
                        score: game.awayScore?.total,
                        isWinner: _isWinner(
                          isFinal: isFinal,
                          teamScore: game.awayScore?.total,
                          opponentScore: game.homeScore?.total,
                        ),
                        isLive: isLive,
                        onTap: onAwayTap,
                        align: CrossAxisAlignment.start,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 92,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      color: theme.colorScheme.outline.withOpacity(0.2),
                    ),
                    Expanded(
                      child: _TeamScoreTile(
                        teamName: game.homeTeam.nickname,
                        logo: game.homeTeam.logo,
                        score: game.homeScore?.total,
                        isWinner: _isWinner(
                          isFinal: isFinal,
                          teamScore: game.homeScore?.total,
                          opponentScore: game.awayScore?.total,
                        ),
                        isLive: isLive,
                        onTap: onHomeTap,
                        align: CrossAxisAlignment.end,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                _DetailPill(
                  icon: Icons.location_on_outlined,
                  label:
                      '${game.venue.name} • ${game.venue.city}, ${game.venue.state}',
                ),
                if (game.broadcast?.network != null)
                  _DetailPill(
                    icon: Icons.tv_outlined,
                    label: game.broadcast!.network!,
                  ),
                _DetailPill(
                  icon: Icons.event_outlined,
                  label: 'Week ${game.week} • ${game.seasonType.toUpperCase()}',
                ),
              ],
            ),
          ),
        ],
      ),
    );

    Widget content = card;
    if (onTap != null) {
      content = InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: card,
      );
    }

    if (onFavoriteToggle == null) {
      return content;
    }

    return Stack(
      children: [
        content,
        Positioned(
          top: 12,
          right: 12,
          child: IconButton(
            onPressed: onFavoriteToggle,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: isFavorite ? AppColors.gold : Colors.grey[500],
              padding: const EdgeInsets.all(10),
            ),
            icon: Icon(
              isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
            ),
            tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
          ),
        ),
      ],
    );
  }

  String _formatGameDate(DateTime date) {
    return '${_weekday(date.weekday)}, ${_month(date.month)} ${date.day} • ${_formatTime(date)}';
  }

  String _weekday(int day) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[(day - 1) % names.length];
  }

  String _month(int month) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return names[(month - 1) % names.length];
  }

  String _formatTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  bool _isWinner({
    required bool isFinal,
    required int? teamScore,
    required int? opponentScore,
  }) {
    if (!isFinal) {
      return false;
    }
    return (teamScore ?? 0) > (opponentScore ?? 0);
  }

  _StatusMeta _statusMeta(GameStatus status, ThemeData theme) {
    switch (status) {
      case GameStatus.scheduled:
        return _StatusMeta(
          label: 'Scheduled',
          color: theme.colorScheme.primary,
          icon: Icons.schedule_outlined,
        );
      case GameStatus.inProgress:
        return _StatusMeta(
          label: 'Live',
          color: AppColors.red,
          icon: Icons.wifi_tethering_outlined,
        );
      case GameStatus.halftime:
        return _StatusMeta(
          label: 'Halftime',
          color: theme.colorScheme.tertiary,
          icon: Icons.timer_outlined,
        );
      case GameStatus.finalScore:
        return _StatusMeta(
          label: 'Final',
          color: AppColors.greenWin,
          icon: Icons.check_circle_outline,
        );
      case GameStatus.postponed:
        return _StatusMeta(
          label: 'Postponed',
          color: theme.colorScheme.onSurfaceVariant,
          icon: Icons.pause_circle_outline,
        );
      case GameStatus.cancelled:
        return _StatusMeta(
          label: 'Cancelled',
          color: theme.colorScheme.error,
          icon: Icons.cancel_outlined,
        );
    }
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.meta});

  final _StatusMeta meta;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: meta.color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(meta.icon, size: 16, color: meta.color),
          const SizedBox(width: 6),
          Text(
            meta.label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: meta.color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamScoreTile extends StatelessWidget {
  const _TeamScoreTile({
    required this.teamName,
    required this.logo,
    required this.score,
    required this.isWinner,
    required this.isLive,
    required this.align,
    this.onTap,
  });

  final String teamName;
  final String logo;
  final int? score;
  final bool isWinner;
  final bool isLive;
  final CrossAxisAlignment align;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final accentColor = isWinner
        ? theme.colorScheme.primary
        : isLive
        ? AppColors.red
        : theme.colorScheme.onSurface;
    final scoreLabel = score != null ? score.toString() : '--';

    final scoreStyle =
        (textTheme.displaySmall ??
                textTheme.headlineMedium ??
                const TextStyle(fontSize: 32))
            .copyWith(fontWeight: FontWeight.w700, color: accentColor);

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: align,
      children: [
        CircleAvatar(
          backgroundColor: Colors.white,
          backgroundImage: logo.isNotEmpty ? NetworkImage(logo) : null,
          radius: 24,
          child: logo.isEmpty
              ? Text(teamName.substring(0, 1), style: textTheme.titleLarge)
              : null,
        ),
        const SizedBox(height: 12),
        Text(
          teamName,
          textAlign: align == CrossAxisAlignment.start
              ? TextAlign.left
              : TextAlign.right,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Text(scoreLabel, style: scoreStyle),
        if (isWinner)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.14),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'WIN',
                style: textTheme.labelSmall?.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );

    if (onTap == null) {
      return content;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: content,
      ),
    );
  }
}

class _DetailPill extends StatelessWidget {
  const _DetailPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceVariant.withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusMeta {
  const _StatusMeta({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;
}
