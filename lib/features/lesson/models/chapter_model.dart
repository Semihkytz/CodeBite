import 'question_model.dart';

class Chapter {
  final String id;
  final int number;
  final String title;
  final String subtitle;
  final String emoji;
  final List<QuestionModel> lessons;
  final bool requiresPremium;

  const Chapter({
    required this.id,
    required this.number,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.lessons,
    this.requiresPremium = false,
  });

  int get totalXp => lessons.fold(0, (sum, l) => sum + l.xpReward);
}
