import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/audio_service.dart';
import '../../../core/services/storage_service.dart';
import '../../home/bloc/home_bloc.dart';
import '../bloc/lesson_bloc.dart';
import '../models/chapter_model.dart';
import '../models/question_model.dart';
import '../models/user_stats.dart';
import '../widgets/code_block.dart';
import '../widgets/drop_slot.dart';
import '../widgets/feedback_panel.dart';
import '../widgets/theory_card.dart';
import '../widgets/type_answer_view.dart';
import 'game_over_screen.dart';
import 'result_screen.dart';

class LessonScreen extends StatelessWidget {
  final StorageService storage;
  final UserStats initialStats;
  final List<QuestionModel> questions;
  final String lessonId;
  final LanguageTrack activeTrack;
  final bool isPremium;
  // Chapter context — used by ResultScreen for next-lesson navigation
  final Chapter? chapter;
  final int lessonIndex;
  // Deprecated params kept for backwards compat (ignored if chapter is set)
  final QuestionModel? nextLesson;
  final String? nextLessonId;

  const LessonScreen({
    super.key,
    required this.storage,
    required this.initialStats,
    required this.questions,
    required this.lessonId,
    required this.activeTrack,
    this.isPremium = false,
    this.chapter,
    this.lessonIndex = 0,
    this.nextLesson,
    this.nextLessonId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LessonBloc(
        storage: storage,
        initialStats: initialStats,
        questions: questions,
        lessonId: lessonId,
        isPremium: isPremium,
      ),
      child: _LessonView(
        storage: storage,
        activeTrack: activeTrack,
        isPremium: isPremium,
        chapter: chapter,
        lessonIndex: lessonIndex,
        nextLesson: nextLesson,
        nextLessonId: nextLessonId,
      ),
    );
  }
}


class _LessonView extends StatelessWidget {
  final StorageService storage;
  final LanguageTrack activeTrack;
  final bool isPremium;
  final Chapter? chapter;
  final int lessonIndex;
  final QuestionModel? nextLesson;
  final String? nextLessonId;

  const _LessonView({
    required this.storage,
    required this.activeTrack,
    this.isPremium = false,
    this.chapter,
    this.lessonIndex = 0,
    this.nextLesson,
    this.nextLessonId,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<LessonBloc, LessonState>(
          listenWhen: (prev, curr) =>
              prev.lessonStatus != curr.lessonStatus &&
              curr.lessonStatus != LessonStatus.active,
          listener: (context, state) {
            if (state.lessonStatus == LessonStatus.gameOver) {
              Navigator.of(context).pushReplacement(PageRouteBuilder(
                pageBuilder: (context, anim, _) => GameOverScreen(
                  userStats: state.userStats,
                  storage: storage,
                ),
                transitionsBuilder: (context, anim, _, child) =>
                    FadeTransition(opacity: anim, child: child),
                transitionDuration: const Duration(milliseconds: 400),
              ));
            } else if (state.lessonStatus == LessonStatus.completed) {
              // Determine next lesson from chapter (preferred) or legacy param
              QuestionModel? nextL = nextLesson;
              String? nextLId = nextLessonId;
              if (chapter != null) {
                final ni = lessonIndex + 1;
                if (ni < chapter!.lessons.length) {
                  nextL = chapter!.lessons[ni];
                  nextLId = nextL.id;
                } else {
                  nextL = null;
                  nextLId = null;
                }
              }
              Navigator.of(context).pushReplacement(PageRouteBuilder(
                pageBuilder: (context, anim, _) => ResultScreen(
                  sessionXp: state.sessionXp,
                  userStats: state.userStats,
                  storage: storage,
                  activeTrack: activeTrack,
                  isPremium: isPremium,
                  chapter: chapter,
                  lessonIndex: lessonIndex,
                  nextLesson: nextL,
                  nextLessonId: nextLId,
                ),
                transitionsBuilder: (context, anim, _, child) =>
                    FadeTransition(opacity: anim, child: child),
                transitionDuration: const Duration(milliseconds: 500),
              ));
            }
          },
        ),
        BlocListener<LessonBloc, LessonState>(
          listenWhen: (prev, curr) =>
              prev.feedbackStatus != curr.feedbackStatus &&
              curr.feedbackStatus != FeedbackStatus.none,
          listener: (context, state) {
            final audio = AudioService(storage);
            if (state.feedbackStatus == FeedbackStatus.correct) {
              audio.playCorrectSound();
            } else if (state.feedbackStatus == FeedbackStatus.incorrect) {
              audio.playIncorrectSound();
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: const Color(0xFF12121F),
        body: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              child: BlocBuilder<LessonBloc, LessonState>(
                builder: (context, state) {
                  return Column(
                    children: [
                      _Header(state: state, isPremium: isPremium),
                      const SizedBox(height: 12),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 400),
                          transitionBuilder: (child, anim) => FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0.05, 0),
                                end: Offset.zero,
                              ).animate(CurvedAnimation(
                                  parent: anim,
                                  curve: Curves.easeOutCubic)),
                              child: child,
                            ),
                          ),
                          child: state.phase == LessonPhase.theory
                              ? const SizedBox.expand(
                                  key: ValueKey('theory'),
                                  child: Center(child: TheoryCard()),
                                )
                              : state.isTypeAnswerMode
                                  ? SizedBox.expand(
                                      key: ValueKey(
                                          'type_${state.currentIndex}'),
                                      child: TypeAnswerView(
                                        state: state,
                                      ),
                                    )
                                  : _PracticeView(
                                      key: ValueKey(
                                          'practice_${state.currentIndex}'),
                                      state: state,
                                    ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            BlocBuilder<LessonBloc, LessonState>(
              buildWhen: (prev, curr) =>
                  prev.feedbackStatus != curr.feedbackStatus,
              builder: (context, state) {
                final visible = state.feedbackStatus != FeedbackStatus.none;
                return AnimatedPositioned(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  bottom: visible ? 0 : -320,
                  left: 0,
                  right: 0,
                  child: FeedbackPanel(
                    status: state.feedbackStatus,
                    hintText: state.currentLesson.hintText,
                    explanationHint: state.currentLesson.explanationHint,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final LessonState state;
  final bool isPremium;

  const _Header({required this.state, this.isPremium = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'CodeBite',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A2A3E),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        state.currentLesson.topic,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: state.progress),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) => LinearProgressIndicator(
                      value: value,
                      minHeight: 7,
                      backgroundColor: const Color(0xFF2A2A3E),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF6C63FF)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Column(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF9800).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: const Color(0xFFFF9800).withValues(alpha: 0.4)),
                ),
                child: Text(
                  '${state.userStats.totalXp} XP',
                  style: const TextStyle(
                    color: Color(0xFFFF9800),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              // ♾️ Premium: show infinity icon instead of hearts
              if (isPremium)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: const Color(0xFFFFD700).withValues(alpha: 0.4)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.all_inclusive_rounded,
                          color: Color(0xFFFFD700), size: 14),
                      SizedBox(width: 4),
                      Text('Pro',
                          style: TextStyle(
                              color: Color(0xFFFFD700),
                              fontSize: 11,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                )
              else
                Row(
                  children: List.generate(
                    UserStats.maxHearts,
                    (i) => Padding(
                      padding: const EdgeInsets.only(left: 3),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: Icon(
                          Icons.favorite,
                          key: ValueKey('h_${i}_${i < state.userStats.hearts}'),
                          color: i < state.userStats.hearts
                              ? const Color(0xFFFF6B6B)
                              : const Color(0xFF3A3A5C),
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Practice View ─────────────────────────────────────────────────────────────

class _PracticeView extends StatefulWidget {
  final LessonState state;

  const _PracticeView({super.key, required this.state});

  @override
  State<_PracticeView> createState() => _PracticeViewState();
}

class _PracticeViewState extends State<_PracticeView>
    with TickerProviderStateMixin {
  late final AnimationController _shakeCtrl;
  late final AnimationController _scaleCtrl;
  late final Animation<double> _shakeAnim;
  late final Animation<double> _scaleAnim;
  bool _showBanner = false;
  bool _showErrorFlash = false;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _scaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 12.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 12.0, end: -12.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -12.0, end: 8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: -8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 0.0), weight: 1),
    ]).animate(_shakeCtrl);
    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.04), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.04, end: 1.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _scaleCtrl, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(covariant _PracticeView old) {
    super.didUpdateWidget(old);
    if (old.state.feedbackStatus == widget.state.feedbackStatus) return;
    if (widget.state.feedbackStatus == FeedbackStatus.incorrect) {
      _shakeCtrl.forward(from: 0);
      setState(() => _showErrorFlash = true);
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) setState(() => _showErrorFlash = false);
      });
    } else if (widget.state.feedbackStatus == FeedbackStatus.correct) {
      _scaleCtrl.forward(from: 0);
      setState(() => _showBanner = true);
      Future.delayed(const Duration(milliseconds: 1400), () {
        if (mounted) setState(() => _showBanner = false);
      });
    }
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    _scaleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedBuilder(
          animation: Listenable.merge([_shakeAnim, _scaleAnim]),
          builder: (context, child) => Transform.translate(
            offset: Offset(_shakeAnim.value, 0),
            child: Transform.scale(scale: _scaleAnim.value, child: child),
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _showErrorFlash
                    ? const Color(0xFFFF6B6B).withValues(alpha: 0.65)
                    : Colors.transparent,
                width: 2,
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final slots = _buildSlots(widget.state);
                if (constraints.maxHeight < 560) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _QuestionTitleCard(
                            title: widget.state.currentLesson.questionTitle),
                        const SizedBox(height: 14),
                        slots,
                        _AvailableBlocks(state: widget.state),
                        _CheckButton(state: widget.state),
                        const SizedBox(height: 16),
                      ],
                    ),
                  );
                }
                return Column(
                  children: [
                    _QuestionTitleCard(
                        title: widget.state.currentLesson.questionTitle),
                    const SizedBox(height: 14),
                    Flexible(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: slots,
                      ),
                    ),
                    _AvailableBlocks(state: widget.state),
                    _CheckButton(state: widget.state),
                    const SizedBox(height: 16),
                  ],
                );
              },
            ),
          ),
        ),
        if (_showBanner) const _CelebBanner(),
      ],
    );
  }

  Widget _buildSlots(LessonState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          state.currentLesson.correctOrder.length,
          (i) => DropSlot(index: i, placedBlock: state.placedBlocks[i]),
        ),
      ),
    );
  }
}

// ─── Celebratory Banner ────────────────────────────────────────────────────────

class _CelebBanner extends StatelessWidget {
  const _CelebBanner();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 16,
      left: 20,
      right: 20,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(
          color: const Color(0xFF58CC02),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF58CC02).withValues(alpha: 0.45),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('🎉', style: TextStyle(fontSize: 20)),
            SizedBox(width: 8),
            Text(
              'Harika! Doğru cevap!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Supporting Widgets ────────────────────────────────────────────────────────

class _QuestionTitleCard extends StatelessWidget {
  final String title;

  const _QuestionTitleCard({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2E),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF3A3A5C)),
        ),
        child: Row(
          children: [
            const Icon(Icons.terminal_rounded,
                color: Color(0xFF00BCD4), size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white70, fontSize: 13.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvailableBlocks extends StatelessWidget {
  final LessonState state;

  const _AvailableBlocks({required this.state});

  @override
  Widget build(BuildContext context) {
    final allBlocks = state.currentLesson.scrambledBlocks;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'KOD BLOKLARI',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.22,
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                // BUG FIX: Use enumerated index to correctly color duplicate blocks
                // (e.g. two "=" blocks would both get colorIndex 0 with indexOf)
                children: (() {
                  final available = List<String>.from(state.availableBlocks);
                  final result = <Widget>[];
                  for (int i = 0; i < allBlocks.length; i++) {
                    final b = allBlocks[i];
                    final idx = available.indexOf(b);
                    if (idx != -1) {
                      available.removeAt(idx);
                      result.add(CodeBlock(label: b, colorIndex: i));
                    }
                  }
                  return result;
                })(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckButton extends StatelessWidget {
  final LessonState state;

  const _CheckButton({required this.state});

  @override
  Widget build(BuildContext context) {
    final allFilled = state.placedBlocks.every((b) => b != null);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: GestureDetector(
        onTap: allFilled
            ? () => context.read<LessonBloc>().add(const CheckAnswer())
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            color: allFilled
                ? const Color(0xFF6C63FF)
                : const Color(0xFF2A2A3E),
            borderRadius: BorderRadius.circular(15),
            boxShadow: allFilled
                ? [
                    BoxShadow(
                      color: const Color(0xFF6C63FF).withValues(alpha: 0.4),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    )
                  ]
                : [],
          ),
          alignment: Alignment.center,
          child: Text(
            'Kontrol Et',
            style: TextStyle(
              color: allFilled ? Colors.white : Colors.white30,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
