part of 'lesson_bloc.dart';

enum LessonPhase { theory, practice }

enum FeedbackStatus { none, correct, incorrect }

enum LessonStatus { active, gameOver, completed }

class LessonState extends Equatable {
  final String lessonId;
  final List<QuestionModel> lessons;
  final int currentIndex;
  final LessonPhase phase;
  final List<String?> placedBlocks;
  final List<String> availableBlocks;
  final FeedbackStatus feedbackStatus;
  final LessonStatus lessonStatus;
  final UserStats userStats;
  final int sessionXp;
  // For typeAnswer questions
  final String typedText;
  // Last XP earned in a single correct answer (accounts for 2x boost)
  final int lastXpEarned;

  const LessonState({
    required this.lessonId,
    required this.lessons,
    required this.currentIndex,
    required this.phase,
    required this.placedBlocks,
    required this.availableBlocks,
    required this.feedbackStatus,
    required this.lessonStatus,
    required this.userStats,
    required this.sessionXp,
    this.typedText = '',
    this.lastXpEarned = 0,
  });

  factory LessonState.initial({
    required UserStats stats,
    required List<QuestionModel> questions,
    required String lessonId,
  }) {
    final first = questions[0];
    // BUG FIX: For typeAnswer questions, correctOrder is empty — use length 0
    final slotCount = first.questionType == QuestionType.typeAnswer
        ? 0
        : first.correctOrder.length;
    return LessonState(
      lessonId: lessonId,
      lessons: questions,
      currentIndex: 0,
      phase: LessonPhase.theory,
      placedBlocks: List.filled(slotCount, null),
      availableBlocks: first.questionType == QuestionType.typeAnswer
          ? []
          : List<String>.from(first.scrambledBlocks),
      feedbackStatus: FeedbackStatus.none,
      lessonStatus: LessonStatus.active,
      userStats: stats,
      sessionXp: 0,
      typedText: '',
      lastXpEarned: 0,
    );
  }

  QuestionModel get currentLesson => lessons[currentIndex];

  bool get isTypeAnswerMode =>
      currentLesson.questionType == QuestionType.typeAnswer;

  double get progress {
    final totalSteps = lessons.length * 2;
    final completedSteps =
        currentIndex * 2 + (phase == LessonPhase.practice ? 1 : 0);
    return completedSteps / totalSteps;
  }

  LessonState copyWith({
    String? lessonId,
    List<QuestionModel>? lessons,
    int? currentIndex,
    LessonPhase? phase,
    List<String?>? placedBlocks,
    List<String>? availableBlocks,
    FeedbackStatus? feedbackStatus,
    LessonStatus? lessonStatus,
    UserStats? userStats,
    int? sessionXp,
    String? typedText,
    int? lastXpEarned,
  }) {
    return LessonState(
      lessonId: lessonId ?? this.lessonId,
      lessons: lessons ?? this.lessons,
      currentIndex: currentIndex ?? this.currentIndex,
      phase: phase ?? this.phase,
      placedBlocks: placedBlocks ?? this.placedBlocks,
      availableBlocks: availableBlocks ?? this.availableBlocks,
      feedbackStatus: feedbackStatus ?? this.feedbackStatus,
      lessonStatus: lessonStatus ?? this.lessonStatus,
      userStats: userStats ?? this.userStats,
      sessionXp: sessionXp ?? this.sessionXp,
      typedText: typedText ?? this.typedText,
      lastXpEarned: lastXpEarned ?? this.lastXpEarned,
    );
  }

  @override
  List<Object?> get props => [
        lessonId,
        lessons,
        currentIndex,
        phase,
        placedBlocks,
        availableBlocks,
        feedbackStatus,
        lessonStatus,
        userStats,
        sessionXp,
        typedText,
        lastXpEarned,
      ];
}
