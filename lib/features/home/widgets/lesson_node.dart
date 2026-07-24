import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../lesson/models/question_model.dart';

// ─── Lesson Node Row ──────────────────────────────────────────────────────────

class LessonNodeRow extends StatelessWidget {
  final QuestionModel lesson;
  final bool isLeft;
  final bool isCompleted;
  final bool isUnlocked;
  final VoidCallback onTap;

  const LessonNodeRow({
    super.key,
    required this.lesson,
    required this.isLeft,
    required this.isCompleted,
    required this.isUnlocked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isLeft ? const Alignment(-0.3, 0) : const Alignment(0.3, 0),
      child: GestureDetector(
        onTap: isUnlocked ? onTap : null,
        child: Opacity(
          opacity: isUnlocked ? 1.0 : 0.5,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NodeCircle(
                lesson: lesson,
                isCompleted: isCompleted,
                isUnlocked: isUnlocked,
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: 110,
                child: Text(
                  lesson.topic,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isUnlocked ? Colors.white : AppColors.textHint,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              StatusBadge(isCompleted: isCompleted, xpReward: lesson.xpReward),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Node Circle ─────────────────────────────────────────────────────────────

class NodeCircle extends StatefulWidget {
  final QuestionModel lesson;
  final bool isCompleted;
  final bool isUnlocked;

  const NodeCircle({
    super.key,
    required this.lesson,
    required this.isCompleted,
    required this.isUnlocked,
  });

  @override
  State<NodeCircle> createState() => _NodeCircleState();
}

class _NodeCircleState extends State<NodeCircle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.08).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
    // Pulse only the active unlocked (next-to-do) node
    if (widget.isUnlocked && !widget.isCompleted) {
      _pulseCtrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  IconData get _topicIcon {
    if (widget.lesson.id.contains('L1') ||
        widget.lesson.id.contains('L4') ||
        widget.lesson.id.contains('L7')) {
      return Icons.data_object_rounded;
    }
    if (widget.lesson.id.contains('L2') ||
        widget.lesson.id.contains('L5') ||
        widget.lesson.id.contains('L8')) {
      return Icons.call_split_rounded;
    }
    if (widget.lesson.id.contains('L3') ||
        widget.lesson.id.contains('L6') ||
        widget.lesson.id.contains('L9')) {
      return Icons.loop_rounded;
    }
    return Icons.code_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final Color circleColor;
    final Color borderColor;
    final Color iconColor;
    final List<BoxShadow> shadows;
    final IconData icon;

    if (widget.isCompleted) {
      circleColor = AppColors.successDark;
      borderColor = AppColors.success;
      iconColor = AppColors.success;
      icon = Icons.check_rounded;
      shadows = [
        BoxShadow(
          color: AppColors.success.withValues(alpha: 0.5),
          blurRadius: 24,
          spreadRadius: 3,
        ),
      ];
    } else if (widget.isUnlocked) {
      circleColor = const Color(0xFF1A1535);
      borderColor = AppColors.primary;
      iconColor = AppColors.primary;
      icon = _topicIcon;
      shadows = [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.45),
          blurRadius: 22,
          spreadRadius: 2,
        ),
      ];
    } else {
      circleColor = AppColors.surface;
      borderColor = AppColors.border;
      iconColor = Colors.white24;
      icon = Icons.lock_rounded;
      shadows = [];
    }

    Widget circle = Container(
      width: 90,
      height: 90,
      decoration: BoxDecoration(
        color: circleColor,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 3),
        boxShadow: shadows,
      ),
      child: Icon(icon, color: iconColor, size: 40),
    );

    // Apply scale pulse only to active (not completed) unlocked nodes
    if (widget.isUnlocked && !widget.isCompleted) {
      circle = AnimatedBuilder(
        animation: _pulseAnim,
        builder: (_, child) => Transform.scale(
          scale: _pulseAnim.value,
          child: child,
        ),
        child: circle,
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        circle,
        if (widget.isCompleted)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.background, width: 2.5),
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 13),
            ),
          ),
      ],
    );
  }
}


// ─── Status Badge ─────────────────────────────────────────────────────────────

class StatusBadge extends StatelessWidget {
  final bool isCompleted;
  final int xpReward;

  const StatusBadge(
      {super.key, required this.isCompleted, required this.xpReward});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: isCompleted
            ? AppColors.success.withValues(alpha: 0.12)
            : AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isCompleted
              ? AppColors.success.withValues(alpha: 0.3)
              : AppColors.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        isCompleted ? 'Tamamlandı' : '+$xpReward XP',
        style: TextStyle(
          color: isCompleted ? AppColors.success : AppColors.primary,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// ─── Path Connector ───────────────────────────────────────────────────────────

class PathConnector extends StatelessWidget {
  final bool fromLeft;

  const PathConnector({super.key, required this.fromLeft});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: CustomPaint(
        size: Size(MediaQuery.of(context).size.width - 48, 52),
        painter: _ConnectorPainter(fromLeft: fromLeft),
      ),
    );
  }
}

class _ConnectorPainter extends CustomPainter {
  final bool fromLeft;

  const _ConnectorPainter({required this.fromLeft});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final leftX = size.width * 0.35;
    final rightX = size.width * 0.65;

    final startX = fromLeft ? leftX : rightX;
    final endX = fromLeft ? rightX : leftX;

    final path = Path()
      ..moveTo(startX, 0)
      ..cubicTo(
        startX,
        size.height * 0.6,
        endX,
        size.height * 0.4,
        endX,
        size.height,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
