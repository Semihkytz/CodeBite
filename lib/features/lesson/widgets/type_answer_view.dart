import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/lesson_bloc.dart';

/// A code-editor styled widget for type-answer questions.
/// The user types code directly into the editor field.
class TypeAnswerView extends StatefulWidget {
  final LessonState state;

  const TypeAnswerView({super.key, required this.state});

  @override
  State<TypeAnswerView> createState() => _TypeAnswerViewState();
}

class _TypeAnswerViewState extends State<TypeAnswerView>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  late final AnimationController _animCtrl;
  late final Animation<double> _scaleAnim;
  bool _showErrorFlash = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.state.typedText);
    _focusNode = FocusNode();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.02), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.02, end: 1.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeInOut));

    // Auto-focus when entering practice mode
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void didUpdateWidget(covariant TypeAnswerView old) {
    super.didUpdateWidget(old);
    // Sync controller if state was reset externally (retry)
    if (widget.state.typedText.isEmpty && _controller.text.isNotEmpty) {
      _controller.clear();
    }
    // React to feedback status changes
    if (old.state.feedbackStatus == widget.state.feedbackStatus) return;
    if (widget.state.feedbackStatus == FeedbackStatus.incorrect) {
      setState(() => _showErrorFlash = true);
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) setState(() => _showErrorFlash = false);
      });
    } else if (widget.state.feedbackStatus == FeedbackStatus.correct) {
      _animCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasText = widget.state.typedText.trim().isNotEmpty;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Question title
            _QuestionLabel(title: widget.state.currentLesson.questionTitle),
            const SizedBox(height: 16),

            // Code editor box
            ScaleTransition(
              scale: _scaleAnim,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D1117),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _showErrorFlash
                        ? const Color(0xFFFF6B6B)
                        : widget.state.feedbackStatus == FeedbackStatus.correct
                            ? const Color(0xFF58CC02)
                            : const Color(0xFF30363D),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _showErrorFlash
                          ? const Color(0xFFFF6B6B).withValues(alpha: 0.2)
                          : widget.state.feedbackStatus == FeedbackStatus.correct
                              ? const Color(0xFF58CC02).withValues(alpha: 0.2)
                              : Colors.transparent,
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Editor header bar
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: const BoxDecoration(
                        color: Color(0xFF161B22),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(13),
                          topRight: Radius.circular(13),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFF5F56),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFFBD2E),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Color(0xFF27C93F),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'solution.code',
                            style: TextStyle(
                              color: Color(0xFF8B949E),
                              fontSize: 11,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Code input area
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Line number
                          const Text(
                            '1',
                            style: TextStyle(
                              color: Color(0xFF6E7681),
                              fontSize: 14,
                              fontFamily: 'monospace',
                              height: 1.6,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              focusNode: _focusNode,
                              enabled: widget.state.feedbackStatus ==
                                  FeedbackStatus.none,
                              onChanged: (val) {
                                context
                                    .read<LessonBloc>()
                                    .add(TypedTextChanged(val));
                              },
                              style: const TextStyle(
                                color: Color(0xFFE6EDF3),
                                fontSize: 14,
                                fontFamily: 'monospace',
                                height: 1.6,
                                letterSpacing: 0.3,
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                                hintText: '// Cevabını buraya yaz...',
                                hintStyle: TextStyle(
                                  color: Color(0xFF484F58),
                                  fontSize: 14,
                                  fontFamily: 'monospace',
                                ),
                              ),
                              maxLines: null,
                              keyboardType: TextInputType.multiline,
                              textInputAction: TextInputAction.newline,
                              cursorColor: const Color(0xFF6C63FF),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Hint chip
            _HintChip(hint: widget.state.currentLesson.hintText),

            const SizedBox(height: 20),

            // Check button
            _CheckButton(
              hasText: hasText,
              feedbackStatus: widget.state.feedbackStatus,
            ),
          ],
        ),
      ),
    );
  }
}


class _QuestionLabel extends StatelessWidget {
  final String title;
  const _QuestionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF3A3A5C)),
      ),
      child: Row(
        children: [
          const Icon(Icons.keyboard_alt_outlined,
              color: Color(0xFF6C63FF), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: Colors.white70, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _HintChip extends StatefulWidget {
  final String hint;
  const _HintChip({required this.hint});

  @override
  State<_HintChip> createState() => _HintChipState();
}

class _HintChipState extends State<_HintChip> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _revealed = !_revealed),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: _revealed
              ? const Color(0xFF1A3A2E)
              : const Color(0xFF1E1E2E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _revealed
                ? const Color(0xFF58CC02).withValues(alpha: 0.5)
                : const Color(0xFF3A3A5C),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _revealed ? Icons.lightbulb : Icons.lightbulb_outline,
              color: _revealed
                  ? const Color(0xFF58CC02)
                  : const Color(0xFF6C63FF),
              size: 16,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                _revealed ? widget.hint : 'İpucu için dokun',
                style: TextStyle(
                  color: _revealed
                      ? const Color(0xFF58CC02)
                      : Colors.white54,
                  fontSize: 13,
                  fontFamily: _revealed ? 'monospace' : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckButton extends StatelessWidget {
  final bool hasText;
  final FeedbackStatus feedbackStatus;

  const _CheckButton({required this.hasText, required this.feedbackStatus});

  @override
  Widget build(BuildContext context) {
    final canCheck = hasText && feedbackStatus == FeedbackStatus.none;
    return GestureDetector(
      onTap: canCheck
          ? () => context.read<LessonBloc>().add(const CheckTypedAnswer())
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          color: canCheck
              ? const Color(0xFF6C63FF)
              : const Color(0xFF2A2A3E),
          borderRadius: BorderRadius.circular(15),
          boxShadow: canCheck
              ? [
                  BoxShadow(
                    color: const Color(0xFF6C63FF).withValues(alpha: 0.4),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  )
                ]
              : [],
        ),
        alignment: Alignment.center,
        child: Text(
          'Kontrol Et',
          style: TextStyle(
            color: canCheck ? Colors.white : Colors.white30,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
