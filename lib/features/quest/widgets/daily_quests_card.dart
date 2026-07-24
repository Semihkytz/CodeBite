import 'package:flutter/material.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/theme/app_colors.dart';
import '../models/daily_quest.dart';

class DailyQuestsCard extends StatefulWidget {
  final StorageService storage;
  final VoidCallback? onQuestClaimed;

  const DailyQuestsCard({
    super.key,
    required this.storage,
    this.onQuestClaimed,
  });

  @override
  State<DailyQuestsCard> createState() => _DailyQuestsCardState();
}

class _DailyQuestsCardState extends State<DailyQuestsCard> {
  late List<DailyQuest> _quests;

  @override
  void initState() {
    super.initState();
    _loadQuests();
  }

  void _loadQuests() {
    setState(() {
      _quests = widget.storage.loadDailyQuests();
    });
  }

  Future<void> _claimReward(DailyQuest quest) async {
    if (!quest.isCompleted || quest.isClaimed) return;

    // Award XP to user
    final stats = widget.storage.loadUserStats();
    final now = DateTime.now();
    final today =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final newDailyXp =
        (stats.lastActiveDate == today ? stats.dailyXp : 0) + quest.rewardXp;

    final newStats = stats.copyWith(
      totalXp: stats.totalXp + quest.rewardXp,
      dailyXp: newDailyXp,
      lastActiveDate: today,
    );
    await widget.storage.saveUserStats(newStats);

    // Update quest state to claimed
    final updated = _quests.map((q) {
      return q.id == quest.id ? q.copyWith(isClaimed: true) : q;
    }).toList();

    await widget.storage.saveDailyQuests(updated);
    setState(() => _quests = updated);

    widget.onQuestClaimed?.call();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Text(quest.iconEmoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 10),
              Text('+${quest.rewardXp} XP Ödülü Kazanıldı! 🎉',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
          backgroundColor: const Color(0xFF58CC02),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🎯', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              const Text(
                'Günlük Görevler',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Her gün 00:00\'da yenilenir',
                  style: TextStyle(color: Color(0xFF6C63FF), fontSize: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._quests.map((q) => _QuestRow(
                quest: q,
                onClaim: () => _claimReward(q),
              )),
        ],
      ),
    );
  }
}

class _QuestRow extends StatelessWidget {
  final DailyQuest quest;
  final VoidCallback onClaim;

  const _QuestRow({
    required this.quest,
    required this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (quest.currentCount / quest.targetCount).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: quest.isCompleted
                ? const Color(0xFF58CC02).withValues(alpha: 0.3)
                : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Text(quest.iconEmoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        quest.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${quest.currentCount}/${quest.targetCount}',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    quest.description,
                    style: const TextStyle(color: Colors.white38, fontSize: 10),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 5,
                      backgroundColor: AppColors.border,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        quest.isCompleted
                            ? const Color(0xFF58CC02)
                            : const Color(0xFF6C63FF),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (quest.isClaimed)
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Color(0xFF58CC02),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded,
                    color: Colors.white, size: 16),
              )
            else if (quest.isCompleted)
              GestureDetector(
                onTap: onClaim,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF9800), Color(0xFFFF5722)],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF9800).withValues(alpha: 0.4),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.bolt_rounded,
                          color: Colors.white, size: 12),
                      const SizedBox(width: 2),
                      Text(
                        '+${quest.rewardXp}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bolt_rounded,
                        color: Colors.white24, size: 12),
                    const SizedBox(width: 2),
                    Text(
                      '+${quest.rewardXp}',
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
