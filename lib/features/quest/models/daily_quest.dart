import 'package:equatable/equatable.dart';

enum DailyQuestType { completeLessons, earnXp, perfectLesson }

class DailyQuest extends Equatable {
  final String id;
  final String title;
  final String description;
  final int rewardXp;
  final int targetCount;
  final int currentCount;
  final bool isCompleted;
  final bool isClaimed;
  final DailyQuestType type;
  final String iconEmoji;

  const DailyQuest({
    required this.id,
    required this.title,
    required this.description,
    required this.rewardXp,
    required this.targetCount,
    this.currentCount = 0,
    this.isCompleted = false,
    this.isClaimed = false,
    required this.type,
    required this.iconEmoji,
  });

  DailyQuest copyWith({
    int? currentCount,
    bool? isCompleted,
    bool? isClaimed,
  }) {
    final newCount = (currentCount ?? this.currentCount).clamp(0, targetCount);
    final completed = isCompleted ?? (newCount >= targetCount);
    return DailyQuest(
      id: id,
      title: title,
      description: description,
      rewardXp: rewardXp,
      targetCount: targetCount,
      currentCount: newCount,
      isCompleted: completed,
      isClaimed: isClaimed ?? this.isClaimed,
      type: type,
      iconEmoji: iconEmoji,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'rewardXp': rewardXp,
        'targetCount': targetCount,
        'currentCount': currentCount,
        'isCompleted': isCompleted,
        'isClaimed': isClaimed,
        'type': type.name,
        'iconEmoji': iconEmoji,
      };

  factory DailyQuest.fromJson(Map<String, dynamic> json) => DailyQuest(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        rewardXp: json['rewardXp'] as int,
        targetCount: json['targetCount'] as int,
        currentCount: json['currentCount'] as int? ?? 0,
        isCompleted: json['isCompleted'] as bool? ?? false,
        isClaimed: json['isClaimed'] as bool? ?? false,
        type: DailyQuestType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => DailyQuestType.completeLessons,
        ),
        iconEmoji: json['iconEmoji'] as String? ?? '🎯',
      );

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        rewardXp,
        targetCount,
        currentCount,
        isCompleted,
        isClaimed,
        type,
        iconEmoji,
      ];
}
