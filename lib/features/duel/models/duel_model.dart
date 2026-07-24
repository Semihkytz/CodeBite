import 'package:equatable/equatable.dart';

class DuelQuestion extends Equatable {
  final String id;
  final String questionText;
  final String? codeSnippet;
  final List<String> options;
  final int correctIndex;

  const DuelQuestion({
    required this.id,
    required this.questionText,
    this.codeSnippet,
    required this.options,
    required this.correctIndex,
  });

  @override
  List<Object?> get props => [id, questionText, codeSnippet, options, correctIndex];
}

enum DuelStatus { active, won, lost, draw }

class DuelMatch extends Equatable {
  final String id;
  final String opponentName;
  final String opponentAvatar;
  final int userScore;
  final int opponentScore;
  final List<DuelQuestion> questions;
  final int currentQuestionIndex;
  final DuelStatus status;

  const DuelMatch({
    required this.id,
    required this.opponentName,
    required this.opponentAvatar,
    this.userScore = 0,
    this.opponentScore = 0,
    required this.questions,
    this.currentQuestionIndex = 0,
    this.status = DuelStatus.active,
  });

  DuelMatch copyWith({
    int? userScore,
    int? opponentScore,
    int? currentQuestionIndex,
    DuelStatus? status,
  }) {
    return DuelMatch(
      id: id,
      opponentName: opponentName,
      opponentAvatar: opponentAvatar,
      userScore: userScore ?? this.userScore,
      opponentScore: opponentScore ?? this.opponentScore,
      questions: questions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
        id,
        opponentName,
        opponentAvatar,
        userScore,
        opponentScore,
        questions,
        currentQuestionIndex,
        status,
      ];
}
