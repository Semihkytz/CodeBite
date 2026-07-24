import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/theme/app_colors.dart';
import '../data/duel_repository.dart';
import '../models/duel_model.dart';
import 'duel_result_screen.dart';

class DuelScreen extends StatefulWidget {
  final StorageService storage;

  const DuelScreen({super.key, required this.storage});

  @override
  State<DuelScreen> createState() => _DuelScreenState();
}

class _DuelScreenState extends State<DuelScreen> with TickerProviderStateMixin {
  late DuelMatch _match;
  late AudioService _audio;

  int _currentIndex = 0;
  int _userScore = 0;
  int _opponentScore = 0;

  int? _selectedIndex;
  bool _answered = false;

  Timer? _timer;
  int _timeLeft = 10;

  @override
  void initState() {
    super.initState();
    _audio = AudioService(widget.storage);
    _match = DuelRepository.createRandomMatch();
    _startTimer();
    _scheduleBotAnswer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timeLeft = 10;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        _onTimeOut();
      }
    });
  }

  void _scheduleBotAnswer() {
    // Bot answers within 2 to 6 seconds
    final delay = 2 + Random().nextInt(4);
    Future.delayed(Duration(seconds: delay), () {
      if (!mounted || _answered && _currentIndex >= _match.questions.length) return;
      // Bot has 70% accuracy
      final botIsCorrect = Random().nextDouble() < 0.7;
      if (botIsCorrect) {
        setState(() => _opponentScore += 100);
      }
    });
  }

  void _onTimeOut() {
    if (_answered) return;
    _selectOption(-1);
  }

  void _selectOption(int index) {
    if (_answered) return;
    _timer?.cancel();

    final q = _match.questions[_currentIndex];
    final isCorrect = index == q.correctIndex;

    if (isCorrect) {
      _audio.playCorrectSound();
      _userScore += 100 + (_timeLeft * 10); // speed bonus
    } else {
      _audio.playIncorrectSound();
    }

    setState(() {
      _selectedIndex = index;
      _answered = true;
    });

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      if (_currentIndex + 1 < _match.questions.length) {
        setState(() {
          _currentIndex++;
          _answered = false;
          _selectedIndex = null;
        });
        _startTimer();
        _scheduleBotAnswer();
      } else {
        _finishMatch();
      }
    });
  }

  void _finishMatch() {
    _timer?.cancel();
    final DuelStatus status;
    if (_userScore > _opponentScore) {
      status = DuelStatus.won;
    } else if (_userScore < _opponentScore) {
      status = DuelStatus.lost;
    } else {
      status = DuelStatus.draw;
    }

    final finishedMatch = _match.copyWith(
      userScore: _userScore,
      opponentScore: _opponentScore,
      status: status,
    );

    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (ctx, anim, _) => DuelResultScreen(
        match: finishedMatch,
        storage: widget.storage,
      ),
      transitionsBuilder: (ctx, anim, _, child) =>
          FadeTransition(opacity: anim, child: child),
      transitionDuration: const Duration(milliseconds: 400),
    ));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _match.questions[_currentIndex];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header bar: User vs Opponent Scores
            _buildScoreHeader(),
            const SizedBox(height: 8),

            // Timer bar
            _buildTimerBar(),
            const SizedBox(height: 16),

            // Question & Options area
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Soru ${_currentIndex + 1} / ${_match.questions.length}',
                      style: const TextStyle(
                          color: Color(0xFF6C63FF),
                          fontSize: 12,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      q.questionText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      ),
                    ),
                    if (q.codeSnippet != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E2E),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          q.codeSnippet!,
                          style: const TextStyle(
                            color: Color(0xFF00BCD4),
                            fontFamily: 'monospace',
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),

                    // Options List
                    ...List.generate(q.options.length, (i) {
                      return _buildOptionTile(i, q.options[i], q.correctIndex);
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreHeader() {
    final username = widget.storage.username.isEmpty
        ? 'Siz'
        : widget.storage.username;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: AppColors.surfaceAlt,
        border: Border(bottom: BorderSide(color: AppColors.borderLight)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // User profile & score
          Row(
            children: [
              const Text('👨‍💻', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(username,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold)),
                  Text('$_userScore Puan',
                      style: const TextStyle(
                          color: Color(0xFF58CC02),
                          fontSize: 12,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),

          const Text('VS',
              style: TextStyle(
                  color: Color(0xFFFF9800),
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic)),

          // Opponent profile & score
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(_match.opponentName,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold)),
                  Text('$_opponentScore Puan',
                      style: const TextStyle(
                          color: Color(0xFFFF6B6B),
                          fontSize: 12,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(width: 8),
              Text(_match.opponentAvatar, style: const TextStyle(fontSize: 22)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimerBar() {
    final progress = _timeLeft / 10.0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Kalan Süre',
                  style: TextStyle(color: Colors.white38, fontSize: 11)),
              Text('$_timeLeft s',
                  style: const TextStyle(
                      color: Color(0xFFFF9800),
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(
                _timeLeft > 3 ? const Color(0xFFFF9800) : const Color(0xFFFF6B6B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionTile(int index, String optionText, int correctIndex) {
    Color bg = AppColors.surface;
    Color border = AppColors.border;
    IconData? icon;

    if (_answered) {
      if (index == correctIndex) {
        bg = const Color(0xFF58CC02).withValues(alpha: 0.18);
        border = const Color(0xFF58CC02);
        icon = Icons.check_circle_rounded;
      } else if (index == _selectedIndex) {
        bg = const Color(0xFFFF6B6B).withValues(alpha: 0.18);
        border = const Color(0xFFFF6B6B);
        icon = Icons.cancel_rounded;
      }
    }

    return GestureDetector(
      onTap: () => _selectOption(index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border, width: 1.5),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                optionText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (icon != null)
              Icon(icon,
                  color: border, size: 20),
          ],
        ),
      ),
    );
  }
}
