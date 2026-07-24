import 'package:equatable/equatable.dart';

enum QuestionType { blockSort, typeAnswer }

class QuestionModel extends Equatable {
  final String id;
  final String topic;
  final String theoryText;
  final String questionTitle;
  final List<String> correctOrder;
  final List<String> scrambledBlocks;
  final String hintText;
  final String explanationHint;
  final int xpReward;
  final QuestionType questionType;
  // For typeAnswer questions — the exact string the user must type
  // (comparison is trimmed + case-insensitive)
  final String typeAnswerCorrect;

  const QuestionModel({
    required this.id,
    required this.topic,
    required this.theoryText,
    required this.questionTitle,
    required this.correctOrder,
    required this.scrambledBlocks,
    required this.hintText,
    required this.explanationHint,
    required this.xpReward,
    this.questionType = QuestionType.blockSort,
    this.typeAnswerCorrect = '',
  });

  @override
  List<Object?> get props => [
        id,
        topic,
        theoryText,
        questionTitle,
        correctOrder,
        scrambledBlocks,
        hintText,
        explanationHint,
        xpReward,
        questionType,
        typeAnswerCorrect,
      ];
}
