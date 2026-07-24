part of 'home_bloc.dart';

enum LanguageTrack {
  dart,
  python,
  javascript,
  kotlin,
  swift,
  sql;

  String get id => name;

  String get displayName => switch (this) {
        LanguageTrack.dart => 'Dart',
        LanguageTrack.python => 'Python',
        LanguageTrack.javascript => 'JavaScript',
        LanguageTrack.kotlin => 'Kotlin',
        LanguageTrack.swift => 'Swift',
        LanguageTrack.sql => 'SQL',
      };

  String get emoji => switch (this) {
        LanguageTrack.dart => '🎯',
        LanguageTrack.python => '🐍',
        LanguageTrack.javascript => '🌐',
        LanguageTrack.kotlin => '🤖',
        LanguageTrack.swift => '🍎',
        LanguageTrack.sql => '🗄️',
      };

  bool get requiresPremium => switch (this) {
        LanguageTrack.swift => true,
        LanguageTrack.sql => true,
        _ => false,
      };
}

class HomeState extends Equatable {
  final UserStats userStats;
  final bool isLoading;
  final LanguageTrack activeTrack;
  final bool isPremium;

  const HomeState({
    required this.userStats,
    this.isLoading = false,
    this.activeTrack = LanguageTrack.dart,
    this.isPremium = false,
  });

  static HomeState loading() => const HomeState(
        userStats: UserStats(
          hearts: UserStats.maxHearts,
          totalXp: 0,
          streak: 0,
          completedLessonIds: [],
          nextHeartRegenTime: 0,
        ),
        isLoading: true,
      );

  HomeState copyWith({
    UserStats? userStats,
    bool? isLoading,
    LanguageTrack? activeTrack,
    bool? isPremium,
  }) =>
      HomeState(
        userStats: userStats ?? this.userStats,
        isLoading: isLoading ?? this.isLoading,
        activeTrack: activeTrack ?? this.activeTrack,
        isPremium: isPremium ?? this.isPremium,
      );

  // ─── Chapter data ─────────────────────────────────────────────────────

  List<Chapter> get currentChapters => switch (activeTrack) {
        LanguageTrack.dart => kDartChapters,
        LanguageTrack.python => kPythonChapters,
        LanguageTrack.javascript => kJsChapters,
        LanguageTrack.kotlin => kKotlinChapters,
        LanguageTrack.swift => kSwiftChapters,
        LanguageTrack.sql => kSqlChapters,
      };

  // Backwards compat for existing code referencing currentLessons
  List<QuestionModel> get currentLessons => currentChapters.first.lessons;

  String get chapterTitle => currentChapters.first.title;

  String get trackEmoji => activeTrack.emoji;
  String get trackName => activeTrack.displayName;

  // ─── Active tracks helpers ───────────────────────────────────────────

  /// Free limit: 2 active tracks max. Premium = unlimited.
  static const int freeTrackLimit = 2;

  List<LanguageTrack> get activeTracksFromStats {
    final saved = userStats.activeTrackIds;
    if (saved.isEmpty) return [LanguageTrack.dart];
    return LanguageTrack.values
        .where((t) => saved.contains(t.id))
        .toList();
  }

  bool isTrackActive(LanguageTrack t) =>
      userStats.activeTrackIds.contains(t.id);

  bool canAddTrack() {
    if (isPremium) return true;
    return activeTracksFromStats.length < freeTrackLimit;
  }

  // ─── Chapter unlock logic ────────────────────────────────────────────

  bool isChapterUnlocked(int chapterIndex) {
    if (chapterIndex == 0) return true;
    final prev = currentChapters[chapterIndex - 1];
    return prev.lessons.every((l) => userStats.isLessonCompleted(l.id));
  }

  bool isChapterAccessible(int chapterIndex) {
    if (!isChapterUnlocked(chapterIndex)) return false;
    final chapter = currentChapters[chapterIndex];
    if (chapter.requiresPremium && !isPremium) return false;
    return true;
  }

  bool isLessonUnlocked(Chapter chapter, int lessonIndex) {
    if (lessonIndex == 0) return true;
    return userStats.isLessonCompleted(chapter.lessons[lessonIndex - 1].id);
  }

  // ─── Heart countdown ─────────────────────────────────────────────────

  int get secondsUntilNextHeart {
    if (userStats.hearts >= UserStats.maxHearts) return 0;
    if (userStats.nextHeartRegenTime == 0) return 0;
    final diff =
        userStats.nextHeartRegenTime - DateTime.now().millisecondsSinceEpoch;
    return diff > 0 ? (diff / 1000).ceil() : 0;
  }

  String get nextHeartCountdown {
    final s = secondsUntilNextHeart;
    if (s <= 0) return '';
    final m = s ~/ 60;
    final sec = s % 60;
    return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  @override
  List<Object?> get props => [userStats, isLoading, activeTrack, isPremium];
}
