import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/storage_service.dart';
import '../../quest/models/daily_quest.dart';
import '../models/question_model.dart';
import '../models/user_stats.dart';

part 'lesson_event.dart';
part 'lesson_state.dart';

class LessonBloc extends Bloc<LessonEvent, LessonState> {
  final StorageService _storage;
  final bool isPremium;

  LessonBloc({
    required StorageService storage,
    required UserStats initialStats,
    required List<QuestionModel> questions,
    required String lessonId,
    this.isPremium = false,
  })  : _storage = storage,
        super(LessonState.initial(
          stats: initialStats,
          questions: questions,
          lessonId: lessonId,
        )) {
    on<StartPractice>(_onStartPractice);
    on<BlockPlaced>(_onBlockPlaced);
    on<BlockRemoved>(_onBlockRemoved);
    on<CheckAnswer>(_onCheckAnswer);
    on<ContinueLesson>(_onContinueLesson);
    on<RetryQuestion>(_onRetryQuestion);
    on<TypedTextChanged>(_onTypedTextChanged);
    on<CheckTypedAnswer>(_onCheckTypedAnswer);
  }

  void _onStartPractice(StartPractice event, Emitter<LessonState> emit) {
    emit(state.copyWith(phase: LessonPhase.practice));
  }

  void _onBlockPlaced(BlockPlaced event, Emitter<LessonState> emit) {
    final newPlaced = List<String?>.from(state.placedBlocks);
    final newAvailable = List<String>.from(state.availableBlocks);

    if (newPlaced[event.slotIndex] != null) {
      newAvailable.add(newPlaced[event.slotIndex]!);
    }
    newPlaced[event.slotIndex] = event.block;
    newAvailable.remove(event.block);

    emit(state.copyWith(
      placedBlocks: newPlaced,
      availableBlocks: newAvailable,
    ));
  }

  void _onBlockRemoved(BlockRemoved event, Emitter<LessonState> emit) {
    final newPlaced = List<String?>.from(state.placedBlocks);
    final newAvailable = List<String>.from(state.availableBlocks);

    if (newPlaced[event.slotIndex] != null) {
      newAvailable.add(newPlaced[event.slotIndex]!);
      newPlaced[event.slotIndex] = null;
    }

    emit(state.copyWith(placedBlocks: newPlaced, availableBlocks: newAvailable));
  }

  Future<void> _onCheckAnswer(
      CheckAnswer event, Emitter<LessonState> emit) async {
    final correct = state.currentLesson.correctOrder;
    final isCorrect = state.placedBlocks.length == correct.length &&
        List.generate(correct.length, (i) => state.placedBlocks[i] == correct[i])
            .every((match) => match);

    await _handleAnswerResult(isCorrect, emit);
  }

  void _onTypedTextChanged(TypedTextChanged event, Emitter<LessonState> emit) {
    emit(state.copyWith(typedText: event.text));
  }

  Future<void> _onCheckTypedAnswer(
      CheckTypedAnswer event, Emitter<LessonState> emit) async {
    final userAnswer = _normalizeCode(state.typedText);
    final correctAnswer = _normalizeCode(state.currentLesson.typeAnswerCorrect);
    final isCorrect = userAnswer == correctAnswer;

    await _handleAnswerResult(isCorrect, emit);
  }

  /// Normalize code for comparison: trim, collapse internal spaces, lowercase
  String _normalizeCode(String code) {
    return code.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
  }

  Future<void> _handleAnswerResult(
      bool isCorrect, Emitter<LessonState> emit) async {
    if (isCorrect) {
      final today = _todayString();
      // ⚡ 2x XP BOOST for premium users
      final xpEarned = isPremium
          ? state.currentLesson.xpReward * 2
          : state.currentLesson.xpReward;

      final newDailyXp =
          (state.userStats.lastActiveDate == today
                  ? state.userStats.dailyXp
                  : 0) +
              xpEarned;

      final newStats = state.userStats.copyWith(
        totalXp: state.userStats.totalXp + xpEarned,
        dailyXp: newDailyXp,
        lastActiveDate: today,
      );
      emit(state.copyWith(
        feedbackStatus: FeedbackStatus.correct,
        userStats: newStats,
        sessionXp: state.sessionXp + xpEarned,
        lastXpEarned: xpEarned,
      ));
      await _storage.saveUserStats(newStats);
    } else {
      // ♾️ UNLIMITED HEARTS for premium — no heart deduction
      if (isPremium) {
        emit(state.copyWith(feedbackStatus: FeedbackStatus.incorrect));
        return;
      }

      // Start heart regen timer on first heart loss from full
      final wasFullHearted = state.userStats.hearts == UserStats.maxHearts;
      final nextRegenTime = wasFullHearted
          ? DateTime.now().millisecondsSinceEpoch + UserStats.heartRegenMs
          : state.userStats.nextHeartRegenTime;

      final newStats = state.userStats.copyWith(
        hearts: state.userStats.hearts - 1,
        nextHeartRegenTime: nextRegenTime,
      );
      emit(state.copyWith(
        feedbackStatus: FeedbackStatus.incorrect,
        userStats: newStats,
      ));
      await _storage.saveUserStats(newStats);
    }
  }

  static String _todayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _onContinueLesson(
      ContinueLesson event, Emitter<LessonState> emit) async {
    final nextIndex = state.currentIndex + 1;
    if (nextIndex >= state.lessons.length) {
      final ids = List<String>.from(state.userStats.completedLessonIds);
      if (!ids.contains(state.lessonId)) ids.add(state.lessonId);

      // ─── Streak tracking with 🛡️ Shield support ───────────────────────
      final todayEpoch = DateTime.now().millisecondsSinceEpoch ~/ 86400000;
      final lastEpoch = _storage.lastStreakEpoch;
      int newStreak = state.userStats.streak;
      int newShields = state.userStats.streakShieldsLeft;

      if (lastEpoch == 0) {
        newStreak = 1;
      } else if (todayEpoch == lastEpoch) {
        // Same day — no change
      } else if (todayEpoch == lastEpoch + 1) {
        newStreak = state.userStats.streak + 1;
      } else {
        // Streak broken — try to use a shield (premium only)
        if (isPremium && newShields > 0) {
          // Shield absorbs the break: keep streak, consume one shield
          newShields -= 1;
          // Don't change newStreak — it stays the same
        } else {
          newStreak = 1; // streak broken, no shield available
        }
      }
      await _storage.setLastStreakEpoch(todayEpoch);

      final newStats = state.userStats.copyWith(
        completedLessonIds: ids,
        streak: newStreak,
        streakShieldsLeft: newShields,
      );

      // 🎯 Update Daily Quests
      final quests = _storage.loadDailyQuests();
      final updatedQuests = quests.map((q) {
        switch (q.type) {
          case DailyQuestType.completeLessons:
            return q.copyWith(currentCount: q.currentCount + 1);
          case DailyQuestType.earnXp:
            return q.copyWith(currentCount: q.currentCount + state.sessionXp);
          case DailyQuestType.perfectLesson:
            return q.copyWith(currentCount: q.currentCount + 1);
        }
      }).toList();
      await _storage.saveDailyQuests(updatedQuests);

      emit(state.copyWith(
        feedbackStatus: FeedbackStatus.none,
        lessonStatus: LessonStatus.completed,
        userStats: newStats,
      ));
      await _storage.saveUserStats(newStats);
      return;
    }

    final next = state.lessons[nextIndex];
    final isTypeAnswer = next.questionType == QuestionType.typeAnswer;
    emit(state.copyWith(
      currentIndex: nextIndex,
      phase: LessonPhase.theory,
      placedBlocks:
          isTypeAnswer ? [] : List.filled(next.correctOrder.length, null),
      availableBlocks:
          isTypeAnswer ? [] : List<String>.from(next.scrambledBlocks),
      feedbackStatus: FeedbackStatus.none,
      typedText: '',
    ));
  }

  void _onRetryQuestion(RetryQuestion event, Emitter<LessonState> emit) {
    // Premium: never game over (unlimited hearts)
    if (!isPremium && state.userStats.hearts <= 0) {
      emit(state.copyWith(
        feedbackStatus: FeedbackStatus.none,
        lessonStatus: LessonStatus.gameOver,
      ));
      return;
    }

    final isTypeAnswer =
        state.currentLesson.questionType == QuestionType.typeAnswer;
    emit(state.copyWith(
      feedbackStatus: FeedbackStatus.none,
      typedText: '',
      placedBlocks: isTypeAnswer
          ? []
          : List.filled(state.currentLesson.correctOrder.length, null),
      availableBlocks: isTypeAnswer
          ? []
          : List<String>.from(state.currentLesson.scrambledBlocks),
    ));
  }
}
