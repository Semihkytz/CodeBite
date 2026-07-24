import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/lesson_bloc.dart';

class FeedbackPanel extends StatelessWidget {
  final FeedbackStatus status;
  final String hintText;
  final String explanationHint;

  const FeedbackPanel({
    super.key,
    required this.status,
    required this.hintText,
    required this.explanationHint,
  });

  bool get _isCorrect => status == FeedbackStatus.correct;

  @override
  Widget build(BuildContext context) {
    final bg =
        _isCorrect ? const Color(0xFF1B5E20) : const Color(0xFF2D0A0A);
    final accent =
        _isCorrect ? const Color(0xFF58CC02) : const Color(0xFFFF4B4B);

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: accent, width: 2)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                _isCorrect ? Icons.star_rounded : Icons.close_rounded,
                color: accent,
                size: 26,
              ),
              const SizedBox(width: 10),
              Text(
                _isCorrect ? 'Harika İş! 🌟' : 'Neredeyse!',
                style: TextStyle(
                  color: accent,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_isCorrect)
            Text(
              'Doğru sıralama! XP kazandın.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 13.5,
                height: 1.5,
              ),
            )
          else
            _ExplanationBox(explanationHint: explanationHint),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () {
              if (_isCorrect) {
                context.read<LessonBloc>().add(const ContinueLesson());
              } else {
                context.read<LessonBloc>().add(const RetryQuestion());
              }
            },
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(
                _isCorrect ? 'Devam Et' : 'Tekrar Dene',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExplanationBox extends StatelessWidget {
  final String explanationHint;

  const _ExplanationBox({required this.explanationHint});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A0505),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFFF4B4B).withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFFFFB74D).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.lightbulb_outline_rounded,
              color: Color(0xFFFFB74D),
              size: 16,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              explanationHint,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 13,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
