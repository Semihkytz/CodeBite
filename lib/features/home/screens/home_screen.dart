import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/storage_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../lesson/models/chapter_model.dart';
import '../../lesson/models/question_model.dart';
import '../../lesson/screens/lesson_screen.dart';
import '../../playground/screens/playground_screen.dart';
import '../../premium/screens/premium_screen.dart';
import '../../quest/widgets/daily_quests_card.dart';
import '../bloc/home_bloc.dart';
import '../widgets/chapter_cards.dart';
import '../widgets/home_top_bar.dart';
import '../widgets/lesson_node.dart';

class HomeScreen extends StatelessWidget {
  final StorageService storage;

  const HomeScreen({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeBloc(storage: storage),
      child: _HomeView(storage: storage),
    );
  }
}

class _HomeView extends StatelessWidget {
  final StorageService storage;

  const _HomeView({required this.storage});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        return Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: [
              HomeTopBar(state: state),
              Expanded(child: _Roadmap(state: state, storage: storage)),
            ],
          ),
        );
      },
    );
  }
}

// ─── Multi-Chapter Roadmap ────────────────────────────────────────────────────

class _Roadmap extends StatelessWidget {
  final HomeState state;
  final StorageService storage;

  const _Roadmap({required this.state, required this.storage});

  @override
  Widget build(BuildContext context) {
    final chapters = state.currentChapters;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      child: Column(
        children: [
          DailyQuestsCard(
            storage: storage,
            onQuestClaimed: () {
              context.read<HomeBloc>().add(const HomeLoaded());
            },
          ),
          const SizedBox(height: 16),
          // 💻 Playground Shortcut Card
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(PageRouteBuilder(
                pageBuilder: (ctx, anim, _) => const PlaygroundScreen(),
                transitionsBuilder: (ctx, anim, _, child) =>
                    FadeTransition(opacity: anim, child: child),
                transitionDuration: const Duration(milliseconds: 300),
              ));
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E1E38), Color(0xFF2A2A4E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: const Color(0xFF6C63FF).withValues(alpha: 0.4)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6C63FF).withValues(alpha: 0.12),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: const Row(
                children: [
                  Text('💻', style: TextStyle(fontSize: 24)),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kod Bahçesi (Playground)',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Dart, Python, JS kütüphanesinde kod yaz & çalıştır',
                          style: TextStyle(
                              color: Colors.white38, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded,
                      color: Color(0xFF6C63FF), size: 14),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          for (int ci = 0; ci < chapters.length; ci++) ...[
            _buildChapterSection(context, chapters[ci], ci),
            const SizedBox(height: 28),
          ],
          ComingSoonBanner(
            trackEmoji: state.trackEmoji,
            trackName: state.trackName,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildChapterSection(
      BuildContext context, Chapter chapter, int ci) {
    final isPremiumLocked = chapter.requiresPremium && !state.isPremium;
    final isProgressionLocked = !state.isChapterUnlocked(ci);

    if (chapter.lessons.isEmpty) {
      return ComingSoonChapterCard(chapter: chapter);
    }

    if (isPremiumLocked) {
      return PremiumChapterTeaser(
        chapter: chapter,
        onTap: () => _openPremium(context),
      );
    }

    if (isProgressionLocked) {
      return LockedChapterCard(chapter: chapter);
    }

    return _UnlockedChapterSection(
      chapter: chapter,
      state: state,
      onLessonTap: (lesson, li) => _onLessonTap(context, chapter, lesson, li),
    );
  }

  void _onLessonTap(BuildContext context, Chapter chapter,
      QuestionModel lesson, int lessonIndex) {
    if (!state.isLessonUnlocked(chapter, lessonIndex)) return;

    // ♾️ Premium users have unlimited hearts — skip the heart gate
    if (!state.isPremium && state.userStats.hearts <= 0) {
      _showNoHeartsSheet(context);
      return;
    }


    Navigator.of(context)
        .push(PageRouteBuilder(
          pageBuilder: (ctx, anim, _) => LessonScreen(
            storage: storage,
            initialStats: state.userStats,
            questions: [lesson],
            lessonId: lesson.id,
            activeTrack: state.activeTrack,
            isPremium: state.isPremium,
            // Chapter context — enables chained next-lesson navigation
            chapter: chapter,
            lessonIndex: lessonIndex,
          ),
          transitionsBuilder: (ctx, anim, _, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 350),
        ))
        .then((_) {
      if (context.mounted) {
        context.read<HomeBloc>().add(const HomeLoaded());
      }
    });
  }


  void _openPremium(BuildContext context) {
    Navigator.of(context)
        .push(PageRouteBuilder(
          pageBuilder: (ctx, anim, _) => PremiumScreen(storage: storage),
          transitionsBuilder: (ctx, anim, _, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 350),
        ))
        .then((_) {
      if (context.mounted) {
        context.read<HomeBloc>().add(const HomeLoaded());
      }
    });
  }

  void _showNoHeartsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => NoHeartsSheet(countdown: state.nextHeartCountdown),
    );
  }
}

// ─── Unlocked Chapter Section ─────────────────────────────────────────────────

class _UnlockedChapterSection extends StatelessWidget {
  final Chapter chapter;
  final HomeState state;
  final void Function(QuestionModel, int) onLessonTap;

  const _UnlockedChapterSection({
    required this.chapter,
    required this.state,
    required this.onLessonTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ChapterBanner(chapter: chapter, state: state),
        const SizedBox(height: 32),
        for (int i = 0; i < chapter.lessons.length; i++) ...[
          LessonNodeRow(
            lesson: chapter.lessons[i],
            isLeft: i.isEven,
            isCompleted:
                state.userStats.isLessonCompleted(chapter.lessons[i].id),
            isUnlocked: state.isLessonUnlocked(chapter, i),
            onTap: () => onLessonTap(chapter.lessons[i], i),
          ),
          if (i < chapter.lessons.length - 1) ...[
            const SizedBox(height: 4),
            PathConnector(fromLeft: i.isEven),
            const SizedBox(height: 4),
          ],
        ],
      ],
    );
  }
}
