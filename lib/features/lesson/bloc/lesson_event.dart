part of 'lesson_bloc.dart';

abstract class LessonEvent extends Equatable {
  const LessonEvent();

  @override
  List<Object?> get props => [];
}

class StartPractice extends LessonEvent {
  const StartPractice();
}

class BlockPlaced extends LessonEvent {
  final String block;
  final int slotIndex;

  const BlockPlaced({required this.block, required this.slotIndex});

  @override
  List<Object?> get props => [block, slotIndex];
}

class BlockRemoved extends LessonEvent {
  final int slotIndex;

  const BlockRemoved({required this.slotIndex});

  @override
  List<Object?> get props => [slotIndex];
}

class CheckAnswer extends LessonEvent {
  const CheckAnswer();
}

class ContinueLesson extends LessonEvent {
  const ContinueLesson();
}

class RetryQuestion extends LessonEvent {
  const RetryQuestion();
}

// ─── Type Answer events ────────────────────────────────────────────────────

class TypedTextChanged extends LessonEvent {
  final String text;
  const TypedTextChanged(this.text);

  @override
  List<Object?> get props => [text];
}

class CheckTypedAnswer extends LessonEvent {
  const CheckTypedAnswer();
}
