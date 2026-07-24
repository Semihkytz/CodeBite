import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../lesson/models/user_stats.dart';
import '../bloc/home_bloc.dart';
import 'language_sheet.dart';

/// Üst navigasyon barı: Logo, dil tab'ları, XP/can chip'leri, günlük hedef
class HomeTopBar extends StatelessWidget {
  final HomeState state;

  const HomeTopBar({super.key, required this.state});

  static const int _dailyXpGoal = 50;

  @override
  Widget build(BuildContext context) {
    void showLanguageSheet() {
      final bloc = context.read<HomeBloc>();
      showModalBottomSheet(
        context: context,
        backgroundColor: AppColors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: const LanguageSheet(),
        ),
      );
    }

    final dailyXp = state.userStats.dailyXp;
    final progress = (dailyXp / _dailyXpGoal).clamp(0.0, 1.0);
    final goalMet = dailyXp >= _dailyXpGoal;

    return SafeArea(
      bottom: false,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          border: const Border(
            bottom: BorderSide(color: AppColors.borderLight, width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Row 1: Logo + Stats ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 16, 10),
              child: Row(
                children: [
                  // Logo
                  RichText(
                    text: const TextSpan(
                      children: [
                        TextSpan(
                          text: 'Code',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: 'Bite',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),

                  // Streak badge
                  _StreakBadge(
                    streak: state.userStats.streak,
                    shieldsLeft: state.isPremium
                        ? state.userStats.streakShieldsLeft
                        : 0,
                  ),
                  const SizedBox(width: 8),

                  // XP Chip
                  XpChip(xp: state.userStats.totalXp),
                  const SizedBox(width: 8),

                  // Hearts Chip
                  HeartsChip(state: state),
                ],
              ),
            ),

            // ── Row 2: Daily goal bar ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              child: Row(
                children: [
                  Icon(
                    goalMet
                        ? Icons.check_circle_rounded
                        : Icons.bolt_rounded,
                    color: goalMet
                        ? AppColors.success
                        : AppColors.xp,
                    size: 13,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    goalMet
                        ? 'Günlük hedef tamamlandı! 🎉'
                        : 'Günlük hedef: $dailyXp/$_dailyXpGoal XP',
                    style: TextStyle(
                      color: goalMet
                          ? AppColors.success
                          : AppColors.textHint,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
            const SizedBox(height: 5),
            // Thin progress bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOutCubic,
                  builder: (context2, val, child2) => LinearProgressIndicator(
                    value: val,
                    minHeight: 4,
                    backgroundColor: AppColors.surfaceVariant,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      goalMet ? AppColors.success : AppColors.xp,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // ── Row 3: Language tabs ──
            _LanguageTabRow(state: state, onManageTap: showLanguageSheet),

            const SizedBox(height: 2),
          ],
        ),
      ),
    );
  }
}

// ─── Language Tab Row ─────────────────────────────────────────────────────────

class _LanguageTabRow extends StatelessWidget {
  final HomeState state;
  final VoidCallback onManageTap;

  const _LanguageTabRow(
      {required this.state, required this.onManageTap});

  @override
  Widget build(BuildContext context) {
    final activeTracks = LanguageTrack.values
        .where((t) => state.userStats.activeTrackIds.contains(t.id))
        .toList();

    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
        children: [
          for (final track in activeTracks) ...[
            _LanguageTab(
              track: track,
              isSelected: state.activeTrack == track,
              onTap: () => context
                  .read<HomeBloc>()
                  .add(LanguageTrackChanged(track)),
            ),
            const SizedBox(width: 6),
          ],
          // "+" manage button
          GestureDetector(
            onTap: onManageTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_rounded, color: AppColors.textHint, size: 14),
                  SizedBox(width: 4),
                  Text(
                    'Dil Ekle',
                    style: TextStyle(
                      color: AppColors.textHint,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageTab extends StatelessWidget {
  final LanguageTrack track;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageTab({
    required this.track,
    required this.isSelected,
    required this.onTap,
  });

  // Per-track accent colors
  static const Map<String, Color> _trackColors = {
    'dart': Color(0xFF00BCD4),
    'python': Color(0xFF3776AB),
    'javascript': Color(0xFFF7DF1E),
    'kotlin': Color(0xFF7F52FF),
    'swift': Color(0xFFFF6B35),
    'sql': Color(0xFF58CC02),
  };

  @override
  Widget build(BuildContext context) {
    final color = _trackColors[track.id] ?? AppColors.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.18)
              : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? color.withValues(alpha: 0.7)
                : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(track.emoji, style: const TextStyle(fontSize: 12)),
            const SizedBox(width: 5),
            Text(
              track.displayName,
              style: TextStyle(
                color: isSelected ? color : AppColors.textHint,
                fontSize: 11,
                fontWeight:
                    isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Streak Badge ─────────────────────────────────────────────────────────────

class _StreakBadge extends StatelessWidget {
  final int streak;
  final int shieldsLeft;
  const _StreakBadge({required this.streak, this.shieldsLeft = 0});

  @override
  Widget build(BuildContext context) {
    if (streak == 0) return const SizedBox.shrink();
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFFF6B35).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: const Color(0xFFFF6B35).withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🔥', style: TextStyle(fontSize: 12)),
              const SizedBox(width: 3),
              Text(
                '$streak',
                style: const TextStyle(
                  color: Color(0xFFFF6B35),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        // 🛡️ Shield indicator badge
        if (shieldsLeft > 0)
          Positioned(
            top: -5,
            right: -5,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF12121F), width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🛡️',
                      style: TextStyle(fontSize: 7)),
                  const SizedBox(width: 2),
                  Text(
                    '$shieldsLeft',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ─── XP Chip ──────────────────────────────────────────────────────────────────

class XpChip extends StatelessWidget {
  final int xp;

  const XpChip({super.key, required this.xp});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.xp.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: AppColors.xp.withValues(alpha: 0.35), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.bolt_rounded, color: AppColors.xp, size: 14),
          const SizedBox(width: 4),
          Text(
            '$xp XP',
            style: const TextStyle(
              color: AppColors.xp,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Hearts Chip ──────────────────────────────────────────────────────────────

class HeartsChip extends StatelessWidget {
  final HomeState state;

  const HeartsChip({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    // ♾️ Premium: show golden infinity chip instead of hearts
    if (state.isPremium) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFFFFD700).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: const Color(0xFFFFD700).withValues(alpha: 0.4)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.all_inclusive_rounded,
                color: Color(0xFFFFD700), size: 14),
            SizedBox(width: 4),
            Text(
              'Pro',
              style: TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    final isFull = state.userStats.hearts >= UserStats.maxHearts;
    final countdown = state.nextHeartCountdown;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              UserStats.maxHearts,
              (i) => Padding(
                padding: const EdgeInsets.only(left: 2),
                child: Icon(
                  Icons.favorite,
                  color: i < state.userStats.hearts
                      ? AppColors.hearts
                      : AppColors.border,
                  size: 14,
                ),
              ),
            ),
          ),
          if (!isFull && countdown.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              countdown,
              style: const TextStyle(
                color: AppColors.xp,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
