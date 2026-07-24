import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/lesson_bloc.dart';

class DropSlot extends StatefulWidget {
  final int index;
  final String? placedBlock;

  const DropSlot({super.key, required this.index, required this.placedBlock});

  @override
  State<DropSlot> createState() => _DropSlotState();
}

class _DropSlotState extends State<DropSlot> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) {
        setState(() => _hovering = true);
        return true;
      },
      onLeave: (_) => setState(() => _hovering = false),
      onAcceptWithDetails: (details) {
        setState(() => _hovering = false);
        context
            .read<LessonBloc>()
            .add(BlockPlaced(block: details.data, slotIndex: widget.index));
      },
      builder: (context, candidateData, rejectedData) {
        final hasBlock = widget.placedBlock != null;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          height: 48,
          margin: const EdgeInsets.symmetric(vertical: 3),
          decoration: BoxDecoration(
            color: _hovering
                ? const Color(0xFF6C63FF).withValues(alpha: 0.15)
                : hasBlock
                    ? const Color(0xFF1E1E2E)
                    : const Color(0xFF2A2A3E),
            borderRadius: BorderRadius.circular(13),
            boxShadow: _hovering
                ? [
                    BoxShadow(
                      color: const Color(0xFF6C63FF).withValues(alpha: 0.35),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ]
                : [],
          ),
          child: hasBlock
              ? _FilledSlot(block: widget.placedBlock!, index: widget.index)
              : CustomPaint(
                  painter: _DashedBorderPainter(
                    hovering: _hovering,
                    radius: 13,
                  ),
                  child: Center(
                    child: Text(
                      '${widget.index + 1}. satır',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.25),
                          fontSize: 12),
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _FilledSlot extends StatelessWidget {
  final String block;
  final int index;

  const _FilledSlot({required this.block, required this.index});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () =>
          context.read<LessonBloc>().add(BlockRemoved(slotIndex: index)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: const Color(0xFF6C63FF).withValues(alpha: 0.55),
            width: 1.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              const Icon(Icons.code, color: Color(0xFF6C63FF), size: 16),
              const SizedBox(width: 8),
              Text(
                block,
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'monospace',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              const Icon(Icons.close, color: Color(0xFF6C63FF), size: 15),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final bool hovering;
  final double radius;

  const _DashedBorderPainter({required this.hovering, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = hovering ? const Color(0xFF6C63FF) : const Color(0xFF3A3A5C)
      ..strokeWidth = hovering ? 2 : 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    const dashLength = 6.0;
    const gapLength = 5.0;

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final end = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) =>
      old.hovering != hovering;
}
