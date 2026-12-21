import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/nudge_models.dart';
import '../state/nudge_controller.dart';
import '../theme/nudge_theme.dart';
import 'mascot_widget.dart';

class OpeningSplashOverlay extends StatefulWidget {
  const OpeningSplashOverlay({
    super.key,
    required this.controller,
    required this.onFinished,
  });

  final NudgeController controller;
  final VoidCallback onFinished;

  @override
  State<OpeningSplashOverlay> createState() => _OpeningSplashOverlayState();
}

class _OpeningSplashOverlayState extends State<OpeningSplashOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  bool _dismissed = false;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _anim.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _finish();
      }
    });
    _anim.forward();
  }

  void _finish() {
    if (_dismissed || !mounted) return;
    _dismissed = true;
    widget.onFinished();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final chosen = widget.controller.hasSelectedLanguage;
    final ta = widget.controller.isTamil;

    final badgeText = !chosen
        ? 'NUDGE.  •  நட்ஜ்.'
        : (ta ? 'நட்ஜ்.' : 'NUDGE.');
    final subtitleText = !chosen
        ? 'POCKET ASSISTANT  •  பாக்கெட் உதவியாளர்'
        : (ta ? 'உன் நக்கல் பாக்கெட் உதவியாளர்' : 'POCKET ASSISTANT • ON DUTY');

    return GestureDetector(
      key: const ValueKey('opening_splash_overlay'),
      onTap: _finish,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: _anim,
        builder: (context, _) {
          final v = _anim.value;

          // 1) Blob drop + bounce settle (0.0 -> 0.38)
          final dropT = (v / 0.34).clamp(0.0, 1.0);
          final dropEase = Curves.bounceOut.transform(dropT);
          final dropY = (1.0 - dropEase) * -130.0;

          // Landing squash right when hitting center
          final pokeT = v < 0.18
              ? 0.0
              : ((v - 0.18) / 0.30).clamp(0.0, 1.0);

          // Subtle playful hop / wave loop
          final loopT = (v * 2.4) % 1.0;

          // 2) Mood progression: poked on drop -> happy -> celebrate sunglasses!
          final MascotMood mood;
          if (v < 0.28) {
            mood = MascotMood.poked;
          } else if (v < 0.56) {
            mood = MascotMood.happy;
          } else {
            mood = MascotMood.celebrate;
          }

          // 3) Title badge pop-in (0.24 -> 0.52)
          final titleT = ((v - 0.24) / 0.28).clamp(0.0, 1.0);
          final titleScale = Curves.easeOutBack.transform(titleT);
          final titleOpacity = (titleT * 1.4).clamp(0.0, 1.0);

          // 4) Subtitle & accent bar (0.38 -> 0.68)
          final subT = ((v - 0.38) / 0.30).clamp(0.0, 1.0);
          final subOpacity = Curves.easeOut.transform(subT);

          // 5) Sparkle rings pop around mascot (0.30 -> 0.72)
          final sparkT = ((v - 0.30) / 0.42).clamp(0.0, 1.0);

          // 6) Smooth exit fade & gentle zoom out (0.82 -> 1.0)
          final exitT = ((v - 0.82) / 0.18).clamp(0.0, 1.0);
          final overlayOpacity = 1.0 - Curves.easeInCubic.transform(exitT);
          final contentScale = 1.0 + Curves.easeIn.transform(exitT) * 0.06;

          return Opacity(
            opacity: overlayOpacity,
            child: Material(
              color: c.bg,
              child: SizedBox.expand(
                child: SafeArea(
                child: Transform.scale(
                  scale: contentScale,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 210,
                            height: 190,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Bursting confetti/lime halo dots on reveal
                                if (sparkT > 0 && sparkT < 1)
                                  CustomPaint(
                                    size: const Size(210, 190),
                                    painter: _SplashSparkPainter(
                                      progress: sparkT,
                                      lime: c.lime,
                                      butter: c.butter,
                                      coral: c.coral,
                                    ),
                                  ),
                                Transform.translate(
                                  offset: Offset(0, dropY),
                                  child: Opacity(
                                    opacity: (v / 0.12).clamp(0.0, 1.0),
                                    child: CustomPaint(
                                      size: const Size(156, 156),
                                      painter: BlobMascotPainter(
                                        mood: mood,
                                        t: loopT,
                                        pokeT: pokeT,
                                        flipT: 0,
                                        blinkT: 0,
                                        gaze: Offset(
                                          math.sin(v * math.pi * 2) * 0.3,
                                          0,
                                        ),
                                        dragOffset: Offset.zero,
                                        isHovering: v >= 0.28,
                                        colors: c,
                                        isDark: isDark,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Opacity(
                            opacity: titleOpacity,
                            child: Transform.scale(
                              scale: titleScale.clamp(0.01, 1.2),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: c.ink,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: c.lime,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  badgeText,
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.3,
                                    color: c.bg,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Opacity(
                            opacity: subOpacity,
                            child: Transform.translate(
                              offset: Offset(0, (1 - subOpacity) * 10),
                              child: Column(
                                children: [
                                  Text(
                                    subtitleText,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.8,
                                      color: c.ink.withValues(alpha: 0.72),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Container(
                                    width: 110,
                                    height: 5,
                                    decoration: BoxDecoration(
                                      color: c.surfaceMuted,
                                      borderRadius: BorderRadius.circular(99),
                                      border: Border.all(
                                        color: c.border,
                                        width: 0.9,
                                      ),
                                    ),
                                    alignment: Alignment.centerLeft,
                                    child: FractionallySizedBox(
                                      widthFactor: v.clamp(0.05, 1.0),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: c.lime,
                                          borderRadius:
                                              BorderRadius.circular(99),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SplashSparkPainter extends CustomPainter {
  const _SplashSparkPainter({
    required this.progress,
    required this.lime,
    required this.butter,
    required this.coral,
  });

  final double progress;
  final Color lime;
  final Color butter;
  final Color coral;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final eased = Curves.easeOutCubic.transform(progress);
    final alpha = (1.0 - Curves.easeIn.transform(progress)).clamp(0.0, 1.0);

    // Expanding soft lime ring
    canvas.drawCircle(
      center,
      36 + eased * 64,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0 * alpha
        ..color = lime.withValues(alpha: alpha * 0.7),
    );

    final palette = [lime, butter, coral];
    for (var i = 0; i < 8; i++) {
      final a = (i / 8) * math.pi * 2 + 0.35;
      final r = 46 + eased * 54;
      final pos = center + Offset(math.cos(a) * r, math.sin(a) * r);
      canvas.drawCircle(
        pos,
        (4.5 * (1 - progress * 0.45)).clamp(1.5, 5.0),
        Paint()..color = palette[i % palette.length].withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SplashSparkPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
