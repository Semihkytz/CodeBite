import 'package:equatable/equatable.dart';

class UserStats extends Equatable {
  static const maxHearts = 5;
  static const heartRegenMs = 15 * 60 * 1000; // 15 minutes in ms
  static const maxShieldsPerMonth = 2;

  final int hearts;
  final int totalXp;
  final int streak;
  final List<String> completedLessonIds;
  final int nextHeartRegenTime; // epoch ms; 0 = hearts full / no timer running
  // Tracks the user is actively learning (max 2 for free, unlimited for premium)
  final List<String> activeTrackIds;
  // XP earned today (resets each calendar day)
  final int dailyXp;
  // Last active date as 'yyyy-MM-dd' string — used to reset dailyXp
  final String lastActiveDate;
  // 🛡️ Streak Shield: how many shields left this month (max 2, premium only)
  final int streakShieldsLeft;
  // 'yyyy-MM' string to detect month change and reset shields
  final String lastShieldResetMonth;

  const UserStats({
    required this.hearts,
    required this.totalXp,
    required this.streak,
    required this.completedLessonIds,
    required this.nextHeartRegenTime,
    this.activeTrackIds = const [],
    this.dailyXp = 0,
    this.lastActiveDate = '',
    this.streakShieldsLeft = 0,
    this.lastShieldResetMonth = '',
  });

  UserStats copyWith({
    int? hearts,
    int? totalXp,
    int? streak,
    List<String>? completedLessonIds,
    int? nextHeartRegenTime,
    List<String>? activeTrackIds,
    int? dailyXp,
    String? lastActiveDate,
    int? streakShieldsLeft,
    String? lastShieldResetMonth,
  }) =>
      UserStats(
        hearts: (hearts ?? this.hearts).clamp(0, maxHearts),
        totalXp: totalXp ?? this.totalXp,
        streak: streak ?? this.streak,
        completedLessonIds: completedLessonIds ?? this.completedLessonIds,
        nextHeartRegenTime: nextHeartRegenTime ?? this.nextHeartRegenTime,
        activeTrackIds: activeTrackIds ?? this.activeTrackIds,
        dailyXp: dailyXp ?? this.dailyXp,
        lastActiveDate: lastActiveDate ?? this.lastActiveDate,
        streakShieldsLeft:
            (streakShieldsLeft ?? this.streakShieldsLeft).clamp(0, maxShieldsPerMonth),
        lastShieldResetMonth: lastShieldResetMonth ?? this.lastShieldResetMonth,
      );

  // O(1) lookup using a Set computed once
  bool isLessonCompleted(String id) => _completedSet.contains(id);

  Set<String> get _completedSet => completedLessonIds.toSet();

  @override
  List<Object?> get props => [
        hearts,
        totalXp,
        streak,
        completedLessonIds,
        nextHeartRegenTime,
        activeTrackIds,
        dailyXp,
        lastActiveDate,
        streakShieldsLeft,
        lastShieldResetMonth,
      ];
}
