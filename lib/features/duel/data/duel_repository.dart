import 'dart:math';
import '../models/duel_model.dart';

class DuelRepository {
  static final _random = Random();

  static const List<(String, String)> _opponents = [
    ('Alex', '👨‍💻'),
    ('Elena', '👩‍💻'),
    ('DevBot 3000', '🤖'),
    ('CodeNinja', '🥷'),
    ('Sera', '👩‍🔬'),
    ('Kaan', '👨‍🎓'),
  ];

  static const List<DuelQuestion> _allQuestions = [
    DuelQuestion(
      id: 'dq1',
      questionText: 'Dart dilinde müdahale edilemeyen sabiti hangisi tanımlar?',
      codeSnippet: 'final vs const',
      options: ['static', 'const', 'var', 'dynamic'],
      correctIndex: 1,
    ),
    DuelQuestion(
      id: 'dq2',
      questionText: 'Python listesine eleman eklemek için hangi metod kullanılır?',
      codeSnippet: 'numbers = [1, 2]',
      options: ['add()', 'push()', 'append()', 'insertEnd()'],
      correctIndex: 2,
    ),
    DuelQuestion(
      id: 'dq3',
      questionText: 'JavaScript\'te hangisi blok kapsamlı (block-scoped) değişkendir?',
      codeSnippet: 'let vs var',
      options: ['var', 'let', 'global', 'define'],
      correctIndex: 1,
    ),
    DuelQuestion(
      id: 'dq4',
      questionText: 'SQL\'de tüm verileri çekmek için hangi karakter kullanılır?',
      codeSnippet: 'SELECT ... FROM users;',
      options: ['ALL', '#', '%', '*'],
      correctIndex: 3,
    ),
    DuelQuestion(
      id: 'dq5',
      questionText: 'Flutter\'da durumu değişebilen Widget türü hangisidir?',
      codeSnippet: 'Widget Hierarchy',
      options: ['StatelessWidget', 'StatefulWidget', 'InheritedWidget', 'BuildWidget'],
      correctIndex: 1,
    ),
    DuelQuestion(
      id: 'dq6',
      questionText: 'Python\'da tek satırlık anonim fonksiyonlara ne ad verilir?',
      codeSnippet: 'def vs lambda',
      options: ['inline', 'lambda', 'quickFunc', 'macro'],
      correctIndex: 1,
    ),
    DuelQuestion(
      id: 'dq7',
      questionText: 'JavaScript\'te "===" operatörü neyi kontrol eder?',
      codeSnippet: '5 === "5"',
      options: ['Sadece Değeri', 'Değer ve Veri Tipini', 'Bellek Adresini', 'Hiçbiri'],
      correctIndex: 1,
    ),
  ];

  static DuelMatch createRandomMatch() {
    final opponent = _opponents[_random.nextInt(_opponents.length)];
    final shuffled = List<DuelQuestion>.from(_allQuestions)..shuffle();
    final selectedQuestions = shuffled.take(5).toList();

    return DuelMatch(
      id: 'match_${DateTime.now().millisecondsSinceEpoch}',
      opponentName: opponent.$1,
      opponentAvatar: opponent.$2,
      questions: selectedQuestions,
    );
  }
}
