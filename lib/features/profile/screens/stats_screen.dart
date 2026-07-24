import 'package:flutter/material.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../home/bloc/home_bloc.dart';
import '../../lesson/data/lesson_data.dart';
import '../../lesson/models/user_stats.dart';

/// 📊 Detaylı istatistik ekranı — sadece Premium kullanıcılara açık
class StatsScreen extends StatelessWidget {
  final UserStats userStats;
  final StorageService storage;
  final bool isPremium;

  const StatsScreen({
    super.key,
    required this.userStats,
    required this.storage,
    required this.isPremium,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          if (!isPremium)
            SliverFillRemaining(child: _PremiumGate())
          else
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SummaryRow(userStats: userStats),
                    const SizedBox(height: 24),
                    _SectionTitle(title: 'Dil Bazlı İlerleme'),
                    const SizedBox(height: 14),
                    _LanguageProgressList(userStats: userStats),
                    const SizedBox(height: 24),
                    _SectionTitle(title: 'Aktivite Özeti'),
                    const SizedBox(height: 14),
                    _ActivitySummary(userStats: userStats),
                    const SizedBox(height: 24),
                    if (isPremium) ...[
                      _SectionTitle(title: 'Streak Kalkanı'),
                      const SizedBox(height: 14),
                      _ShieldCard(userStats: userStats),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      backgroundColor: AppColors.surfaceAlt,
      pinned: true,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded,
            color: Colors.white, size: 20),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: const Text(
        'İstatistiklerim',
        style: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 16),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text(
            '✨ Pro',
            style: TextStyle(
              color: Colors.black,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Summary Row ──────────────────────────────────────────────────────────────

class _SummaryRow extends StatelessWidget {
  final UserStats userStats;
  const _SummaryRow({required this.userStats});

  @override
  Widget build(BuildContext context) {
    final totalLessons = userStats.completedLessonIds.length;
    return Row(
      children: [
        Expanded(
          child: _SumCard(
            icon: Icons.bolt_rounded,
            color: const Color(0xFFFF9800),
            label: 'Toplam XP',
            value: '${userStats.totalXp}',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SumCard(
            icon: Icons.local_fire_department_rounded,
            color: const Color(0xFFFF6B35),
            label: 'Seri',
            value: '${userStats.streak} gün',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SumCard(
            icon: Icons.check_circle_rounded,
            color: AppColors.success,
            label: 'Ders',
            value: '$totalLessons',
          ),
        ),
      ],
    );
  }
}

class _SumCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _SumCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: Colors.white38, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

// ─── Language Progress ────────────────────────────────────────────────────────

class _LanguageProgressList extends StatelessWidget {
  final UserStats userStats;

  const _LanguageProgressList({required this.userStats});

  static final _allChapters = {
    LanguageTrack.dart: kDartChapters,
    LanguageTrack.python: kPythonChapters,
    LanguageTrack.javascript: kJsChapters,
    LanguageTrack.kotlin: kKotlinChapters,
    LanguageTrack.swift: kSwiftChapters,
    LanguageTrack.sql: kSqlChapters,
  };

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
    return Column(
      children: LanguageTrack.values.map((track) {
        final chapters = _allChapters[track]!;
        final total = chapters.fold<int>(0, (s, c) => s + c.lessons.length);
        final done = chapters.fold<int>(
          0,
          (s, c) => s +
              c.lessons.where((l) => userStats.isLessonCompleted(l.id)).length,
        );
        final progress = total == 0 ? 0.0 : done / total;
        final color =
            _trackColors[track.id] ?? AppColors.primary;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _LanguageProgressRow(
            track: track,
            done: done,
            total: total,
            progress: progress,
            color: color,
          ),
        );
      }).toList(),
    );
  }
}

class _LanguageProgressRow extends StatelessWidget {
  final LanguageTrack track;
  final int done;
  final int total;
  final double progress;
  final Color color;

  const _LanguageProgressRow({
    required this.track,
    required this.done,
    required this.total,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                track.emoji,
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  track.displayName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$done / $total ders',
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) => LinearProgressIndicator(
                value: value,
                minHeight: 6,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            progress == 0
                ? 'Henüz başlanmadı'
                : progress == 1.0
                    ? '✅ Tamamlandı!'
                    : '${(progress * 100).round()}% tamamlandı',
            style: TextStyle(
              color: progress == 1.0 ? AppColors.success : Colors.white38,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Activity Summary ─────────────────────────────────────────────────────────

class _ActivitySummary extends StatelessWidget {
  final UserStats userStats;
  const _ActivitySummary({required this.userStats});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _ActivityRow(
            icon: Icons.bolt_rounded,
            color: const Color(0xFFFF9800),
            label: 'Bugünkü XP',
            value: '${userStats.dailyXp} XP',
          ),
          const Divider(color: AppColors.border, height: 20),
          _ActivityRow(
            icon: Icons.star_rounded,
            color: AppColors.primary,
            label: 'Toplam XP',
            value: '${userStats.totalXp} XP',
          ),
          const Divider(color: AppColors.border, height: 20),
          _ActivityRow(
            icon: Icons.local_fire_department_rounded,
            color: const Color(0xFFFF6B35),
            label: 'Mevcut Seri',
            value: '${userStats.streak} gün',
          ),
          const Divider(color: AppColors.border, height: 20),
          _ActivityRow(
            icon: Icons.school_rounded,
            color: AppColors.success,
            label: 'Tamamlanan Ders',
            value: '${userStats.completedLessonIds.length}',
          ),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _ActivityRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

// ─── Shield Card ──────────────────────────────────────────────────────────────

class _ShieldCard extends StatelessWidget {
  final UserStats userStats;
  const _ShieldCard({required this.userStats});

  @override
  Widget build(BuildContext context) {
    final shields = userStats.streakShieldsLeft;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF6C63FF).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: const Color(0xFF6C63FF).withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          // Shield icons
          Row(
            children: List.generate(
              UserStats.maxShieldsPerMonth,
              (i) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(
                  '🛡️',
                  style: TextStyle(
                    fontSize: 28,
                    color: i < shields
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.2),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$shields / ${UserStats.maxShieldsPerMonth} Kalkan',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Bu ay kalan seri koruması. Her ay otomatik yenilenir.',
                  style: TextStyle(color: Colors.white38, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Section Title ────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

// ─── Premium Gate ─────────────────────────────────────────────────────────────

class _PremiumGate extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFFD700).withValues(alpha: 0.1),
              ),
              child: const Icon(Icons.bar_chart_rounded,
                  color: Color(0xFFFFD700), size: 40),
            ),
            const SizedBox(height: 20),
            const Text(
              'Detaylı İstatistikler',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Dil bazlı ilerleme, aktivite geçmişi ve kalkan durumunu\ngörmek için Pro\'ya geç.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white38, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                '✨ Pro\'ya Geç',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
