import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/nudge_theme.dart';

class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({super.key, required this.burstTick});

  final int burstTick;

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  final List<_Particle> _particles = [];
  final _rng = math.Random();

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void didUpdateWidget(covariant ConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.burstTick != oldWidget.burstTick && widget.burstTick > 0) {
      _spawnBurst();
    }
  }

  void _spawnBurst() {
    _particles.clear();
    for (var i = 0; i < 28; i++) {
      final angle = -math.pi / 2 + (_rng.nextDouble() - 0.5) * math.pi * 1.3;
      final speed = 160 + _rng.nextDouble() * 240;
      _particles.add(
        _Particle(
          vx: math.cos(angle) * speed,
          vy: math.sin(angle) * speed,
          size: 5 + _rng.nextDouble() * 6,
          spin: (_rng.nextDouble() - 0.5) * 10,
          colorIndex: i % 4,
          isCircle: i % 3 == 0,
        ),
      );
    }
    _ctrl.forward(from: 0);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          if (!_ctrl.isAnimating || _particles.isEmpty) {
            return const SizedBox.shrink();
          }
          return CustomPaint(
            size: Size.infinite,
            painter: _ConfettiPainter(
              progress: _ctrl.value,
              particles: _particles,
              palette: [c.lime, c.coral, c.butter, c.ink],
            ),
          );
        },
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.vx,
    required this.vy,
    required this.size,
    required this.spin,
    required this.colorIndex,
    required this.isCircle,
  });

  final double vx;
  final double vy;
  final double size;
  final double spin;
  final int colorIndex;
  final bool isCircle;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({
    required this.progress,
    required this.particles,
    required this.palette,
  });

  final double progress;
  final List<_Particle> particles;
  final List<Color> palette;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width * 0.5, size.height * 0.28);
    final t = progress;
    final gravity = 520.0;
    final alpha = (1.0 - Curves.easeIn.transform(t)).clamp(0.0, 1.0);

    for (final p in particles) {
      final x = origin.dx + p.vx * t;
      final y = origin.dy + p.vy * t + 0.5 * gravity * t * t;
      final paint = Paint()
        ..color = palette[p.colorIndex].withValues(alpha: alpha);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.spin * t);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size * 0.45, paint);
      } else {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.6,
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
