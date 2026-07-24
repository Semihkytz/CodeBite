import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/lesson/models/user_stats.dart';
import '../../features/quest/models/daily_quest.dart';

class StorageService {
  static const _heartsKey = 'hearts';
  static const _xpKey = 'xp';
  static const _streakKey = 'streak';
  static const _completedLessonsKey = 'completed_lessons';
  static const _nextHeartRegenKey = 'next_heart_regen';
  static const _isLoggedInKey = 'is_logged_in';
  static const _usernameKey = 'username';
  static const _isPremiumKey = 'is_premium';
  static const _lastStreakEpochKey = 'last_streak_epoch';
  static const _activeTrackIdsKey = 'active_track_ids';
  static const _dailyXpKey = 'daily_xp';
  static const _lastActiveDateKey = 'last_active_date';
  static const _streakShieldsLeftKey = 'streak_shields_left';
  static const _lastShieldResetMonthKey = 'last_shield_reset_month';

  final SharedPreferences _prefs;

  StorageService._(this._prefs);

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService._(prefs);
  }

  // ─── Auth ────────────────────────────────────────────────────────────────

  bool get isLoggedIn => _prefs.getBool(_isLoggedInKey) ?? false;
  String get username => _prefs.getString(_usernameKey) ?? '';

  Future<void> login(String username) async {
    await Future.wait([
      _prefs.setBool(_isLoggedInKey, true),
      _prefs.setString(_usernameKey, username),
    ]);
  }

  Future<void> logout() async {
    // Sadece auth bilgilerini sil — kullanıcının XP/streak/ders verisi korunur
    await Future.wait([
      _prefs.remove(_isLoggedInKey),
      _prefs.remove(_usernameKey),
    ]);
  }

  // ─── Premium ─────────────────────────────────────────────────────────────

  bool get isPremium => _prefs.getBool(_isPremiumKey) ?? false;

  Future<void> setPremium(bool value) async {
    await _prefs.setBool(_isPremiumKey, value);
  }

  static const _soundEnabledKey = 'sound_enabled';

  bool get soundEnabled => _prefs.getBool(_soundEnabledKey) ?? true;

  Future<void> setSoundEnabled(bool value) async {
    await _prefs.setBool(_soundEnabledKey, value);
  }

  // ─── Streak ──────────────────────────────────────────────────────────────

  int get lastStreakEpoch => _prefs.getInt(_lastStreakEpochKey) ?? 0;

  Future<void> setLastStreakEpoch(int epochDay) async {
    await _prefs.setInt(_lastStreakEpochKey, epochDay);
  }

  // ─── Active Tracks ───────────────────────────────────────────────────────

  List<String> get activeTrackIds =>
      _prefs.getStringList(_activeTrackIdsKey) ?? ['dart'];

  Future<void> setActiveTrackIds(List<String> ids) async {
    await _prefs.setStringList(_activeTrackIdsKey, ids);
  }

  // ─── UserStats ───────────────────────────────────────────────────────────

  UserStats loadUserStats() {
    final today = _todayString();
    final thisMonth = _thisMonthString();
    final lastDate = _prefs.getString(_lastActiveDateKey) ?? '';
    final lastShieldMonth = _prefs.getString(_lastShieldResetMonthKey) ?? '';

    // Reset dailyXp when the calendar date changes
    final dailyXp =
        lastDate == today ? (_prefs.getInt(_dailyXpKey) ?? 0) : 0;

    // Reset shields at the start of each new month (premium only — shields
    // are set to 2 when premium is purchased; this refills them monthly)
    final storedShields = _prefs.getInt(_streakShieldsLeftKey) ?? 0;
    final shields = (isPremium && lastShieldMonth != thisMonth)
        ? UserStats.maxShieldsPerMonth
        : storedShields;

    return UserStats(
      hearts: _prefs.getInt(_heartsKey) ?? UserStats.maxHearts,
      totalXp: _prefs.getInt(_xpKey) ?? 0,
      streak: _prefs.getInt(_streakKey) ?? 0,
      completedLessonIds: _prefs.getStringList(_completedLessonsKey) ?? [],
      nextHeartRegenTime: _prefs.getInt(_nextHeartRegenKey) ?? 0,
      activeTrackIds: activeTrackIds,
      dailyXp: dailyXp,
      lastActiveDate: lastDate,
      streakShieldsLeft: shields,
      lastShieldResetMonth: lastShieldMonth.isEmpty ? thisMonth : lastShieldMonth,
    );
  }

  Future<void> saveUserStats(UserStats stats) async {
    await Future.wait([
      _prefs.setInt(_heartsKey, stats.hearts),
      _prefs.setInt(_xpKey, stats.totalXp),
      _prefs.setInt(_streakKey, stats.streak),
      _prefs.setStringList(_completedLessonsKey, stats.completedLessonIds),
      _prefs.setInt(_nextHeartRegenKey, stats.nextHeartRegenTime),
      _prefs.setStringList(_activeTrackIdsKey, stats.activeTrackIds),
      _prefs.setInt(_dailyXpKey, stats.dailyXp),
      _prefs.setString(_lastActiveDateKey, stats.lastActiveDate),
      _prefs.setInt(_streakShieldsLeftKey, stats.streakShieldsLeft),
      _prefs.setString(_lastShieldResetMonthKey, stats.lastShieldResetMonth),
    ]);
  }

  static const _dailyQuestsKey = 'daily_quests';
  static const _dailyQuestsDateKey = 'daily_quests_date';

  List<DailyQuest> loadDailyQuests() {
    final today = _todayString();
    final savedDate = _prefs.getString(_dailyQuestsDateKey) ?? '';

    if (savedDate != today) {
      // Date changed or first run — generate fresh quests for today
      final freshQuests = _generateFreshQuests();
      saveDailyQuests(freshQuests);
      _prefs.setString(_dailyQuestsDateKey, today);
      return freshQuests;
    }

    final jsonList = _prefs.getStringList(_dailyQuestsKey);
    if (jsonList == null || jsonList.isEmpty) {
      final freshQuests = _generateFreshQuests();
      saveDailyQuests(freshQuests);
      _prefs.setString(_dailyQuestsDateKey, today);
      return freshQuests;
    }

    try {
      return jsonList
          .map((str) => DailyQuest.fromJson(json.decode(str)))
          .toList();
    } catch (_) {
      final freshQuests = _generateFreshQuests();
      saveDailyQuests(freshQuests);
      return freshQuests;
    }
  }

  Future<void> saveDailyQuests(List<DailyQuest> quests) async {
    final jsonList = quests.map((q) => json.encode(q.toJson())).toList();
    await Future.wait([
      _prefs.setStringList(_dailyQuestsKey, jsonList),
      _prefs.setString(_dailyQuestsDateKey, _todayString()),
    ]);
  }

  static List<DailyQuest> _generateFreshQuests() {
    return const [
      DailyQuest(
        id: 'q_lessons',
        title: 'Ders Tamamlayıcı',
        description: 'Bugün 2 ders bitir',
        rewardXp: 30,
        targetCount: 2,
        type: DailyQuestType.completeLessons,
        iconEmoji: '🎓',
      ),
      DailyQuest(
        id: 'q_xp',
        title: 'XP Avcısı',
        description: 'Bugün 50 XP kazan',
        rewardXp: 25,
        targetCount: 50,
        type: DailyQuestType.earnXp,
        iconEmoji: '⚡',
      ),
      DailyQuest(
        id: 'q_perfect',
        title: 'Kusursuz Usta',
        description: 'Hata yapmadan 1 ders tamamla',
        rewardXp: 40,
        targetCount: 1,
        type: DailyQuestType.perfectLesson,
        iconEmoji: '💎',
      ),
    ];
  }

  static String _todayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static String _thisMonthString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }
}
