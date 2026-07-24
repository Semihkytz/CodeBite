import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/services/storage_service.dart';
import '../../home/bloc/home_bloc.dart';
import '../models/chapter_model.dart';
import '../models/question_model.dart';
import '../models/user_stats.dart';
import 'lesson_screen.dart';

class ResultScreen extends StatefulWidget {
  final int sessionXp;
  final UserStats userStats;
  final StorageService storage;

  /// Chapter context — used to navigate to the next lesson in sequence
  final Chapter? chapter;
  final int lessonIndex;

  /// Pre-computed next lesson (set by LessonScreen based on chapter)
  final QuestionModel? nextLesson;
  final String? nextLessonId;

  /// Which track was being studied — used to restore it on home
  final LanguageTrack activeTrack;
  final bool isPremium;

  const ResultScreen({
    super.key,
    required this.sessionXp,
    required this.userStats,
    required this.storage,
    required this.activeTrack,
    this.isPremium = false,
    this.chapter,
    this.lessonIndex = 0,
    this.nextLesson,
    this.nextLessonId,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with TickerProviderStateMixin {
  late final AnimationController _mainCtrl;
  late final AnimationController _confettiCtrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  late final Animation<double> _xpScale;
  final _particles = <_Particle>[];

  @override
  void initState() {
    super.initState();

    // Confetti particles
    final rng = math.Random();
    for (int i = 0; i < 30; i++) {
      _particles.add(_Particle(
        x: rng.nextDouble(),
        y: -0.1 - rng.nextDouble() * 0.4,
        vx: (rng.nextDouble() - 0.5) * 0.6,
        vy: 0.3 + rng.nextDouble() * 0.5,
        color: _confettiColors[rng.nextInt(_confettiColors.length)],
        size: 6 + rng.nextDouble() * 8,
        angle: rng.nextDouble() * math.pi * 2,
        spin: (rng.nextDouble() - 0.5) * 0.15,
      ));
    }

    _confettiCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..forward();

    _mainCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fade = CurvedAnimation(parent: _mainCtrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _mainCtrl, curve: Curves.easeOutCubic));
    _xpScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.7, end: 1.08), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.08, end: 1.0), weight: 0.4),
    ]).animate(CurvedAnimation(
        parent: _mainCtrl,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOutBack)));

    _mainCtrl.forward();
  }

  static const _confettiColors = [
    Color(0xFF6C63FF),
    Color(0xFFFF6B6B),
    Color(0xFFFFD700),
    Color(0xFF58CC02),
    Color(0xFF00BCD4),
    Color(0xFFAB47BC),
    Color(0xFFFF9800),
  ];

  @override
  void dispose() {
    _mainCtrl.dispose();
    _confettiCtrl.dispose();
    super.dispose();
  }

  void _goHome() {
    // Pop back to HomeScreen (which is the first route)
    // pushReplacement was used to open ResultScreen, so we need popUntil
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _goNextLesson() {
    if (widget.nextLesson == null || widget.nextLessonId == null) return;

    // The next lesson index in the chapter
    final nextIndex = widget.lessonIndex + 1;
    final ch = widget.chapter;

    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (ctx, anim, _) => LessonScreen(
        storage: widget.storage,
        initialStats: widget.userStats,
        questions: [widget.nextLesson!],
        lessonId: widget.nextLessonId!,
        activeTrack: widget.activeTrack,
        isPremium: widget.isPremium,
        // Pass chapter context so the NEXT result screen also knows what follows
        chapter: ch,
        lessonIndex: nextIndex,
      ),
      transitionsBuilder: (ctx, anim, _, child) =>
          FadeTransition(opacity: anim, child: child),
      transitionDuration: const Duration(milliseconds: 350),
    ));
  }

  @override
  Widget build(BuildContext context) {
    // Premium: next lesson is always available (no heart gate)
    final hasNext = widget.nextLesson != null &&
        (widget.isPremium || widget.userStats.hearts > 0);

    return Scaffold(
      backgroundColor: const Color(0xFF0E0E1A),
      body: Stack(
        children: [
          // Confetti layer
          AnimatedBuilder(
            animation: _confettiCtrl,
            builder: (context, child) => CustomPaint(
              size: MediaQuery.of(context).size,
              painter: _ConfettiPainter(
                  particles: _particles, t: _confettiCtrl.value),
            ),
          ),

          // Main content
          SafeArea(
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      _TrophyHero(xpScale: _xpScale),
                      const SizedBox(height: 20),
                      const Text(
                        'Harika iş çıkardın! 🎉',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Dersi başarıyla tamamladın',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.45),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Stats row
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              icon: Icons.bolt_rounded,
                              color: const Color(0xFFFF9800),
                              label: widget.isPremium ? '2x Boost!' : 'Kazanılan',
                              value: '+${widget.sessionXp} XP',
                              badge: widget.isPremium ? '2x' : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.local_fire_department_rounded,
                              color: const Color(0xFFFF6B6B),
                              label: 'Seri',
                              value: '${widget.userStats.streak} gün',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: widget.isPremium
                                ? _StatCard(
                                    icon: Icons.all_inclusive_rounded,
                                    color: const Color(0xFFFFD700),
                                    label: 'Can',
                                    value: '♾️ Pro',
                                  )
                                : _StatCard(
                                    icon: Icons.favorite_rounded,
                                    color: const Color(0xFFFF6B6B),
                                    label: 'Can',
                                    value:
                                        '${widget.userStats.hearts}/${UserStats.maxHearts}',
                                  ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Total XP card
                      _TotalXpCard(totalXp: widget.userStats.totalXp),

                      const Spacer(),

                      // Action buttons
                      if (hasNext) ...[
                        _PrimaryButton(
                          label: 'Sonraki Derse Geç →',
                          icon: Icons.play_arrow_rounded,
                          gradient: const [
                            Color(0xFF58CC02),
                            Color(0xFF35A800),
                          ],
                          onTap: _goNextLesson,
                        ),
                        const SizedBox(height: 12),
                        _SecondaryButton(
                          label: 'Ana Sayfaya Dön',
                          icon: Icons.home_rounded,
                          onTap: _goHome,
                        ),
                      ] else ...[
                        _PrimaryButton(
                          label: 'Ana Sayfaya Dön',
                          icon: Icons.home_rounded,
                          gradient: const [
                            Color(0xFF6C63FF),
                            Color(0xFF4A3FCC),
                          ],
                          onTap: _goHome,
                        ),
                      ],

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Trophy Hero ──────────────────────────────────────────────────────────────

class _TrophyHero extends StatelessWidget {
  final Animation<double> xpScale;
  const _TrophyHero({required this.xpScale});

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: xpScale,
      child: Container(
        width: 110,
        height: 110,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(colors: [
            Color(0xFFFFF59D),
            Color(0xFFFFD700),
          ]),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFD700).withValues(alpha: 0.45),
              blurRadius: 32,
              spreadRadius: 4,
            ),
          ],
        ),
        child: const Icon(Icons.emoji_events_rounded,
            size: 58, color: Colors.black87),
      ),
    );
  }
}

// ─── Stat Card ────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String? badge;

  const _StatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.25)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 6),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(color: Colors.white38, fontSize: 10),
              ),
            ],
          ),
        ),
        // Optional badge (e.g. '2x' for XP boost)
        if (badge != null)
          Positioned(
            top: -8,
            right: -6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                ),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.5),
                    blurRadius: 6,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Text(
                badge!,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ─── Total XP Card ────────────────────────────────────────────────────────────

class _TotalXpCard extends StatelessWidget {
  final int totalXp;
  const _TotalXpCard({required this.totalXp});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF3A3A5C)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.star_rounded,
                color: Color(0xFF6C63FF), size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Toplam Deneyim Puanı',
                    style:
                        TextStyle(color: Colors.white54, fontSize: 11)),
                const SizedBox(height: 3),
                Text(
                  '$totalXp XP',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.trending_up_rounded,
              color: Color(0xFF58CC02), size: 26),
        ],
      ),
    );
  }
}

// ─── Buttons ──────────────────────────────────────────────────────────────────

class _PrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _PrimaryButton({
    required this.label,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(17),
          boxShadow: [
            BoxShadow(
              color: gradient.first.withValues(alpha: 0.45),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _SecondaryButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2E),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFF3A3A5C)),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white54, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Confetti Painter ─────────────────────────────────────────────────────────

class _Particle {
  double x, y, vx, vy, size, angle, spin;
  final Color color;

  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.color,
    required this.size,
    required this.angle,
    required this.spin,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_Particle> particles;
  final double t;

  const _ConfettiPainter({required this.particles, required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in particles) {
      final cx = (p.x + p.vx * t) * size.width;
      final cy = (p.y + p.vy * t) * size.height;
      final alpha = (1.0 - (t * t)).clamp(0.0, 1.0);
      if (alpha <= 0) continue;
      paint.color = p.color.withValues(alpha: alpha);
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(p.angle + p.spin * t * 10);
      final half = p.size / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-half, -half / 2, p.size, p.size / 2),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
