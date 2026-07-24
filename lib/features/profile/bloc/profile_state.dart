part of 'profile_bloc.dart';

class Achievement {
  final String id;
  final String emoji;
  final String title;
  final String description;
  final bool unlocked;

  const Achievement({
    required this.id,
    required this.emoji,
    required this.title,
    required this.description,
    required this.unlocked,
  });
}

class ProfileState extends Equatable {
  final UserStats userStats;
  final String username;
  final bool isPremium;
  final bool isLoading;

  const ProfileState({
    required this.userStats,
    required this.username,
    this.isPremium = false,
    this.isLoading = false,
  });

  static ProfileState loading() => const ProfileState(
        userStats: UserStats(
          hearts: UserStats.maxHearts,
          totalXp: 0,
          streak: 0,
          completedLessonIds: [],
          nextHeartRegenTime: 0,
        ),
        username: '',
        isLoading: true,
      );

  // ─── Tier ────────────────────────────────────────────────────────────────

  String get tierName {
    if (userStats.totalXp >= 1500) return 'Elmas Lig';
    if (userStats.totalXp >= 800) return 'Altın Lig';
    if (userStats.totalXp >= 300) return 'Gümüş Lig';
    return 'Bronz Lig';
  }

  String get tierEmoji {
    if (userStats.totalXp >= 1500) return '💎';
    if (userStats.totalXp >= 800) return '🥇';
    if (userStats.totalXp >= 300) return '🥈';
    return '🥉';
  }

  Color get tierColor {
    if (userStats.totalXp >= 1500) return const Color(0xFF00BCD4);
    if (userStats.totalXp >= 800) return const Color(0xFFFFD700);
    if (userStats.totalXp >= 300) return const Color(0xFFC0C0C0);
    return const Color(0xFFCD7F32);
  }

  // ─── Achievements ─────────────────────────────────────────────────────

  List<Achievement> get achievements => [
        Achievement(
          id: 'first_step',
          emoji: '🌟',
          title: 'İlk Adım',
          description: 'İlk dersini tamamla',
          unlocked: userStats.completedLessonIds.isNotEmpty,
        ),
        Achievement(
          id: 'chapter1',
          emoji: '🎓',
          title: 'Temel Uzmanı',
          description: 'Bölüm 1\'i tamamla',
          unlocked: userStats.completedLessonIds.length >= 3,
        ),
        Achievement(
          id: 'functions',
          emoji: '⚙️',
          title: 'Fonksiyon Ustası',
          description: 'Bölüm 2\'yi tamamla',
          unlocked: userStats.completedLessonIds.length >= 6,
        ),
        Achievement(
          id: 'streak3',
          emoji: '🔥',
          title: 'Alev Alev',
          description: '3 günlük seri yap',
          unlocked: userStats.streak >= 3,
        ),
        Achievement(
          id: 'streak7',
          emoji: '⚡',
          title: 'Haftalık Kahraman',
          description: '7 günlük seri yap',
          unlocked: userStats.streak >= 7,
        ),
        Achievement(
          id: 'xp200',
          emoji: '💎',
          title: 'XP Avcısı',
          description: '200 XP kazan',
          unlocked: userStats.totalXp >= 200,
        ),
        Achievement(
          id: 'xp500',
          emoji: '🏆',
          title: 'XP Ustası',
          description: '500 XP kazan',
          unlocked: userStats.totalXp >= 500,
        ),
        Achievement(
          id: 'pro',
          emoji: '👑',
          title: 'Pro Üye',
          description: 'CodeBite Pro\'ya katıl',
          unlocked: isPremium,
        ),
      ];

  int get unlockedCount => achievements.where((a) => a.unlocked).length;

  @override
  List<Object?> get props => [userStats, username, isPremium, isLoading];
}
