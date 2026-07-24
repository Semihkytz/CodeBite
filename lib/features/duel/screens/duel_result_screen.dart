import 'package:flutter/material.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/theme/app_colors.dart';
import '../models/duel_model.dart';
import 'duel_screen.dart';

class DuelResultScreen extends StatefulWidget {
  final DuelMatch match;
  final StorageService storage;

  const DuelResultScreen({
    super.key,
    required this.match,
    required this.storage,
  });

  @override
  State<DuelResultScreen> createState() => _DuelResultScreenState();
}

class _DuelResultScreenState extends State<DuelResultScreen> {
  int _xpEarned = 0;

  @override
  void initState() {
    super.initState();
    _applyResultReward();
  }

  Future<void> _applyResultReward() async {
    final audio = AudioService(widget.storage);
    int reward = 0;

    if (widget.match.status == DuelStatus.won) {
      reward = 50;
      audio.playVictorySound();
    } else if (widget.match.status == DuelStatus.draw) {
      reward = 20;
      audio.playCorrectSound();
    } else {
      reward = 10;
      audio.playIncorrectSound();
    }

    setState(() => _xpEarned = reward);

    // Save XP reward to user stats
    final stats = widget.storage.loadUserStats();
    final now = DateTime.now();
    final today =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final newDailyXp =
        (stats.lastActiveDate == today ? stats.dailyXp : 0) + reward;

    final newStats = stats.copyWith(
      totalXp: stats.totalXp + reward,
      dailyXp: newDailyXp,
      lastActiveDate: today,
    );
    await widget.storage.saveUserStats(newStats);
  }

  @override
  Widget build(BuildContext context) {
    final isWon = widget.match.status == DuelStatus.won;
    final isDraw = widget.match.status == DuelStatus.draw;

    final title = isWon
        ? 'ZAFER! 🏆'
        : isDraw
            ? 'BERABERE! 🤝'
            : 'YENİLGİ 💔';
    final color = isWon
        ? const Color(0xFFFFD700)
        : isDraw
            ? const Color(0xFF00BCD4)
            : const Color(0xFFFF6B6B);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.15),
                  border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
                ),
                child: Center(
                  child: Text(
                    isWon
                        ? '🏆'
                        : isDraw
                            ? '🤝'
                            : '💔',
                    style: const TextStyle(fontSize: 48),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: TextStyle(
                  color: color,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isWon
                  ? 'Rakibini mağlup ettin!'
                  : isDraw
                      ? 'Dengeli bir mücadele oldu.'
                      : 'Bir dahaki sefere daha hızlı ol!',
                style: const TextStyle(color: Colors.white54, fontSize: 14),
              ),
              const SizedBox(height: 32),

              // Match Score Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text('Siz',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 13)),
                        const SizedBox(height: 6),
                        Text(
                          '${widget.match.userScore}',
                          style: const TextStyle(
                            color: Color(0xFF58CC02),
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const Text('—',
                        style: TextStyle(color: Colors.white24, fontSize: 20)),
                    Column(
                      children: [
                        Text(widget.match.opponentName,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13)),
                        const SizedBox(height: 6),
                        Text(
                          '${widget.match.opponentScore}',
                          style: const TextStyle(
                            color: Color(0xFFFF6B6B),
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // XP Reward Badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF9800).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: const Color(0xFFFF9800).withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bolt_rounded,
                        color: Color(0xFFFF9800), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '+$_xpEarned XP Ödülü Kazanıldı',
                      style: const TextStyle(
                        color: Color(0xFFFF9800),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Rematch & Home buttons
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pushReplacement(PageRouteBuilder(
                    pageBuilder: (ctx, anim, _) =>
                        DuelScreen(storage: widget.storage),
                    transitionsBuilder: (ctx, anim, _, child) =>
                        FadeTransition(opacity: anim, child: child),
                    transitionDuration: const Duration(milliseconds: 350),
                  ));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Tekrar Oyna',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white60,
                  minimumSize: const Size(double.infinity, 50),
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Ana Sayfaya Dön'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
