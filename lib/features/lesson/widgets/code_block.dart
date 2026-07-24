import 'package:flutter/material.dart';

const List<Color> _palette = [
  Color(0xFF6C63FF),
  Color(0xFF00BCD4),
  Color(0xFFFF6B6B),
  Color(0xFF4CAF50),
  Color(0xFFFF9800),
];

class CodeBlock extends StatefulWidget {
  final String label;
  final int colorIndex;

  const CodeBlock({super.key, required this.label, required this.colorIndex});

  @override
  State<CodeBlock> createState() => _CodeBlockState();
}

class _CodeBlockState extends State<CodeBlock> {
  bool _dragging = false;

  Color get _color => _palette[widget.colorIndex % _palette.length];

  @override
  Widget build(BuildContext context) {
    return Draggable<String>(
      data: widget.label,
      onDragStarted: () => setState(() => _dragging = true),
      onDragEnd: (_) => setState(() => _dragging = false),
      onDraggableCanceled: (velocity, offset) => setState(() => _dragging = false),
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(
          scale: 0.95,
          child: _Chip(color: _color, label: widget.label),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: _Chip(color: _color, label: widget.label),
      ),
      child: AnimatedScale(
        scale: _dragging ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: _Chip(color: _color, label: widget.label),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final Color color;
  final String label;

  const _Chip({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.95),
            color.withValues(alpha: 0.72),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.15),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontFamily: 'monospace',
          fontSize: 13.5,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.2,
          shadows: [
            Shadow(
              color: Colors.black38,
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
      ),
    );
  }
}
