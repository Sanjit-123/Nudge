import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/nudge_models.dart';
import '../theme/nudge_theme.dart';

class MascotStage extends StatefulWidget {
  const MascotStage({
    super.key,
    required this.mood,
    required this.speech,
    required this.onPoke,
    this.strings = const AppStrings(AppLanguage.en),
    this.onDoubleTap,
    this.onTickle,
    this.onSquishRelease,
    this.gazeTarget = Offset.zero,
    this.compact = false,
  });

  final MascotMood mood;
  final String speech;
  final VoidCallback onPoke;
  final AppStrings strings;
  final VoidCallback? onDoubleTap;
  final VoidCallback? onTickle;
  final VoidCallback? onSquishRelease;
  /// Normalized (-1..1, -1..1) gaze vector across the screen.
  final Offset gazeTarget;
  final bool compact;

  @override
  State<MascotStage> createState() => _MascotStageState();
}

class _MascotStageState extends State<MascotStage>
    with TickerProviderStateMixin {
  late final AnimationController _loopCtrl;
  late final AnimationController _pokeCtrl;
  late final AnimationController _flipCtrl;
  late final AnimationController _blinkCtrl;
  Timer? _blinkTimer;

  double _idleLookX = 0;
  Offset _dragOffset = Offset.zero;
  bool _isDragging = false;
  bool _isHovering = false;

  @override
  void initState() {
    super.initState();
    _loopCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();

    _pokeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );

    _flipCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 580),
    );

    _blinkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 145),
    );

    _scheduleNextBlink();
  }

  void _scheduleNextBlink() {
    _blinkTimer?.cancel();
    final nextMs = 1800 + math.Random().nextInt(2500);
    _blinkTimer = Timer(Duration(milliseconds: nextMs), () async {
      if (!mounted) return;
      await _blinkCtrl.forward();
      await _blinkCtrl.reverse();
      if (mounted) {
        setState(() {
          final choices = [-0.8, 0.0, 0.0, 0.8];
          _idleLookX = choices[math.Random().nextInt(choices.length)];
        });
        _scheduleNextBlink();
      }
    });
  }

  @override
  void didUpdateWidget(covariant MascotStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.mood != oldWidget.mood &&
        (widget.mood == MascotMood.poked ||
            widget.mood == MascotMood.celebrate ||
            widget.mood == MascotMood.tickled)) {
      _pokeCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _loopCtrl.dispose();
    _pokeCtrl.dispose();
    _flipCtrl.dispose();
    _blinkCtrl.dispose();
    super.dispose();
  }

  void _handleTap() {
    _pokeCtrl.forward(from: 0);
    widget.onPoke();
  }

  void _handleDoubleTap() {
    _flipCtrl.forward(from: 0);
    widget.onDoubleTap?.call();
  }

  void _handleLongPress() {
    _pokeCtrl.forward(from: 0);
    widget.onTickle?.call();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    final size = widget.compact ? 88.0 : 114.0;
    final effectiveGaze = widget.gazeTarget != Offset.zero
        ? widget.gazeTarget
        : Offset(_idleLookX, 0);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: _handleTap,
        onDoubleTap: _handleDoubleTap,
        onLongPress: _handleLongPress,
        onPanStart: (_) => setState(() => _isDragging = true),
        onPanUpdate: (details) {
          setState(() {
            final next = _dragOffset + details.delta;
            _dragOffset = Offset(
              next.dx.clamp(-24.0, 24.0),
              next.dy.clamp(-18.0, 18.0),
            );
          });
        },
        onPanEnd: (_) {
          setState(() {
            _isDragging = false;
            _dragOffset = Offset.zero;
          });
          _pokeCtrl.forward(from: 0);
          widget.onSquishRelease?.call();
        },
        onPanCancel: () {
          setState(() {
            _isDragging = false;
            _dragOffset = Offset.zero;
          });
        },
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: _isHovering && !_isDragging ? 1.012 : 1.0,
          duration: const Duration(milliseconds: 160),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 14,
              vertical: widget.compact ? 10 : 14,
            ),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: c.border, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: c.border,
                  offset: const Offset(0, 4),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: size,
                  height: size,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([
                      _loopCtrl,
                      _pokeCtrl,
                      _flipCtrl,
                      _blinkCtrl,
                    ]),
                    builder: (context, _) {
                      return CustomPaint(
                        painter: BlobMascotPainter(
                          mood: widget.mood,
                          t: _loopCtrl.value,
                          pokeT: _pokeCtrl.value,
                          flipT: _flipCtrl.value,
                          blinkT: _blinkCtrl.value,
                          gaze: effectiveGaze,
                          dragOffset: _dragOffset,
                          isHovering: _isHovering,
                          colors: c,
                          isDark:
                              Theme.of(context).brightness == Brightness.dark,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: _badgeColor(widget.mood, c),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(color: c.border, width: 1),
                              ),
                              child: Text(
                                widget.strings.moodLabel(widget.mood),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                  color: widget.mood == MascotMood.alarm ||
                                          widget.mood == MascotMood.tickled
                                      ? Colors.white
                                      : const Color(0xFF151518),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            widget.strings.tapMe,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: c.inkMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.14),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        ),
                        child: Text(
                          widget.speech,
                          key: ValueKey(widget.speech),
                          style: TextStyle(
                            fontSize: widget.compact ? 13.5 : 14.5,
                            height: 1.32,
                            fontWeight: FontWeight.w600,
                            color: c.ink,
                          ),
                        ),
                      ),
                      if (!widget.compact) ...[
                        const SizedBox(height: 8),
                        Text(
                          widget.strings.stageGestureHint,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: c.inkMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _badgeColor(MascotMood mood, NudgeColors c) {
    switch (mood) {
      case MascotMood.alarm:
      case MascotMood.tickled:
      case MascotMood.love:
      case MascotMood.angry:
        return c.coral;
      case MascotMood.celebrate:
      case MascotMood.listening:
      case MascotMood.hyper:
      case MascotMood.happy:
      case MascotMood.laugh:
        return c.lime;
      case MascotMood.judging:
      case MascotMood.dramatic:
      case MascotMood.sleeping:
      case MascotMood.poked:
      case MascotMood.shy:
      case MascotMood.dizzy:
      case MascotMood.idle:
        return c.butter;
    }
  }
}

class BuddyArenaMascot extends StatefulWidget {
  const BuddyArenaMascot({
    super.key,
    required this.mood,
    required this.gazeTarget,
    required this.emoteTick,
    required this.flipTick,
    this.punchTick = 0,
    required this.emoteSymbol,
    required this.onPoke,
    required this.onDoubleTap,
    required this.onTickle,
    required this.onSquishRelease,
    this.onScratchDrag,
    this.maxDrag = 34.0,
    this.canvasSize = 185.0,
  });

  final MascotMood mood;
  final Offset gazeTarget;
  final int emoteTick;
  final int flipTick;
  final int punchTick;
  final String emoteSymbol;
  final VoidCallback onPoke;
  final VoidCallback onDoubleTap;
  final VoidCallback onTickle;
  final VoidCallback onSquishRelease;
  final VoidCallback? onScratchDrag;
  final double maxDrag;
  final double canvasSize;

  @override
  State<BuddyArenaMascot> createState() => _BuddyArenaMascotState();
}

class _BuddyArenaMascotState extends State<BuddyArenaMascot>
    with TickerProviderStateMixin {
  late final AnimationController _loopCtrl;
  late final AnimationController _pokeCtrl;
  late final AnimationController _flipCtrl;
  late final AnimationController _blinkCtrl;
  late final AnimationController _emoteCtrl;
  late final AnimationController _punchCtrl;
  Timer? _blinkTimer;
  Offset _dragOffset = Offset.zero;
  bool _isHovering = false;
  int _scratchSteps = 0;

  @override
  void initState() {
    super.initState();
    _loopCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
    _pokeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _flipCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
    _blinkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 145),
    );
    _emoteCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _punchCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _scheduleNextBlink();
  }

  void _scheduleNextBlink() {
    _blinkTimer?.cancel();
    _blinkTimer = Timer(
      Duration(milliseconds: 1800 + math.Random().nextInt(2200)),
      () async {
        if (!mounted) return;
        await _blinkCtrl.forward();
        await _blinkCtrl.reverse();
        if (mounted) _scheduleNextBlink();
      },
    );
  }

  @override
  void didUpdateWidget(covariant BuddyArenaMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.emoteTick != oldWidget.emoteTick) {
      _pokeCtrl.forward(from: 0);
      _emoteCtrl.forward(from: 0);
    }
    if (widget.flipTick != oldWidget.flipTick) {
      _flipCtrl.forward(from: 0);
    }
    if (widget.punchTick != oldWidget.punchTick) {
      _punchCtrl.forward(from: 0);
      _pokeCtrl.forward(from: 0);
      _emoteCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _loopCtrl.dispose();
    _pokeCtrl.dispose();
    _flipCtrl.dispose();
    _blinkCtrl.dispose();
    _emoteCtrl.dispose();
    _punchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: () {
          _pokeCtrl.forward(from: 0);
          _emoteCtrl.forward(from: 0);
          widget.onPoke();
        },
        onDoubleTap: () {
          _flipCtrl.forward(from: 0);
          widget.onDoubleTap();
        },
        onLongPress: () {
          _pokeCtrl.forward(from: 0);
          _emoteCtrl.forward(from: 0);
          widget.onTickle();
        },
        onPanUpdate: (d) {
          setState(() {
            final next = _dragOffset + d.delta;
            _dragOffset = Offset(
              next.dx.clamp(-widget.maxDrag, widget.maxDrag),
              next.dy.clamp(-widget.maxDrag * 0.75, widget.maxDrag * 0.75),
            );
          });
          if (widget.onScratchDrag != null) {
            _scratchSteps++;
            if (_scratchSteps >= 12) {
              _scratchSteps = 0;
              widget.onScratchDrag!();
            }
          }
        },
        onPanEnd: (_) {
          _scratchSteps = 0;
          setState(() => _dragOffset = Offset.zero);
          _pokeCtrl.forward(from: 0);
          widget.onSquishRelease();
        },
        onPanCancel: () {
          _scratchSteps = 0;
          setState(() => _dragOffset = Offset.zero);
        },
        child: SizedBox(
          width: widget.canvasSize + 30,
          height: widget.canvasSize + 10,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: Listenable.merge([
                  _loopCtrl,
                  _pokeCtrl,
                  _flipCtrl,
                  _blinkCtrl,
                  _punchCtrl,
                ]),
                builder: (_, _) => CustomPaint(
                  size: Size(widget.canvasSize, widget.canvasSize),
                  painter: BlobMascotPainter(
                    mood: widget.mood,
                    t: _loopCtrl.value,
                    pokeT: _pokeCtrl.value,
                    flipT: _flipCtrl.value,
                    punchT: _punchCtrl.value,
                    blinkT: _blinkCtrl.value,
                    gaze: widget.gazeTarget,
                    dragOffset: _dragOffset,
                    isHovering: _isHovering,
                    colors: c,
                    isDark: Theme.of(context).brightness == Brightness.dark,
                  ),
                ),
              ),
              AnimatedBuilder(
                animation: _emoteCtrl,
                builder: (_, _) {
                  if (!_emoteCtrl.isAnimating) return const SizedBox.shrink();
                  final p = _emoteCtrl.value;
                  final opacity = (1.0 - Curves.easeIn.transform(p)).clamp(0.0, 1.0);
                  return Positioned(
                    top: 18 - p * 34,
                    right: 20 + math.sin(p * math.pi * 2) * 8,
                    child: Opacity(
                      opacity: opacity,
                      child: Transform.scale(
                        scale: 0.9 + math.sin(p * math.pi) * 0.45,
                        child: Text(
                          widget.emoteSymbol,
                          style: const TextStyle(fontSize: 26),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BlobAvatar extends StatefulWidget {
  const BlobAvatar({
    super.key,
    required this.mood,
    this.size = 140,
  });

  final MascotMood mood;
  final double size;

  @override
  State<BlobAvatar> createState() => _BlobAvatarState();
}

class _BlobAvatarState extends State<BlobAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, _) => CustomPaint(
          painter: BlobMascotPainter(
            mood: widget.mood,
            t: _ctrl.value,
            pokeT: 0,
            flipT: 0,
            blinkT: 0,
            gaze: Offset.zero,
            dragOffset: Offset.zero,
            isHovering: false,
            colors: c,
            isDark: Theme.of(context).brightness == Brightness.dark,
          ),
        ),
      ),
    );
  }
}

class BlobMascotPainter extends CustomPainter {
  BlobMascotPainter({
    required this.mood,
    required this.t,
    required this.pokeT,
    required this.flipT,
    this.punchT = 0,
    required this.blinkT,
    required this.gaze,
    required this.dragOffset,
    required this.isHovering,
    required this.colors,
    required this.isDark,
    this.mouthOpenForFood = false,
  });

  final MascotMood mood;
  final double t;
  final double pokeT;
  final double flipT;
  final double punchT;
  final double blinkT;
  final Offset gaze;
  final Offset dragOffset;
  final bool isHovering;
  final NudgeColors colors;
  final bool isDark;
  final bool mouthOpenForFood;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final angle = t * 2 * math.pi;

    // Jelly spring squish when poked
    final pokeWave = pokeT > 0
        ? math.sin(pokeT * math.pi * 3.5) * (1 - pokeT) * 0.24
        : 0.0;

    // Drag-to-squish stretch
    final stretchX = 1.0 + (dragOffset.dx.abs() / 65.0) - (dragOffset.dy / 90.0);
    final stretchY = 1.0 - (dragOffset.dx.abs() / 90.0) + (dragOffset.dy / 65.0);

    double sx = (1.0 + math.sin(angle) * 0.038 + pokeWave) * stretchX;
    double sy = (1.0 - math.sin(angle) * 0.038 - pokeWave) * stretchY;
    double dx = dragOffset.dx * 0.45 + gaze.dx * 3.0;
    double dy = dragOffset.dy * 0.45 + gaze.dy * 2.0;
    double tilt = gaze.dx * 0.06 + (dragOffset.dx * 0.008);

    // Punch impact compression & recoil
    if (punchT > 0 && punchT < 1) {
      final impact = math.sin(punchT * math.pi * 2) * (1 - punchT);
      sx *= 1.0 + impact.abs() * 0.28;
      sy *= 1.0 - impact.abs() * 0.22;
      dx += impact * 14.0;
      tilt += impact * 0.22;
    }

    // Double-tap 360 backflip
    if (flipT > 0 && flipT < 1) {
      final eased = Curves.easeInOutBack.transform(flipT);
      tilt += eased * math.pi * 2;
      dy -= math.sin(flipT * math.pi) * (h * 0.16);
    }

    if (mood == MascotMood.alarm) {
      dx += math.sin(angle * 9) * 3.8;
      dy += math.cos(angle * 7) * 2.2;
      sx = 1.0 + math.sin(angle * 5) * 0.07;
      sy = 1.0 - math.sin(angle * 5) * 0.07;
    } else if (mood == MascotMood.angry) {
      dx += math.sin(angle * 11) * 2.2;
      sx = 1.05 + math.sin(angle * 4) * 0.04;
      sy = 0.96 - math.sin(angle * 4) * 0.04;
    } else if (mood == MascotMood.dizzy) {
      tilt += math.sin(angle * 3) * 0.16;
      dx += math.cos(angle * 4) * 4.0;
    } else if (mood == MascotMood.happy || mood == MascotMood.laugh) {
      final freq = mood == MascotMood.laugh ? 5 : 3;
      final hop = math.sin(angle * freq).abs();
      dy -= hop * (h * 0.09);
      sx = 1.0 - hop * 0.06;
      sy = 1.0 + hop * 0.07;
    } else if (mood == MascotMood.celebrate) {
      final jump = math.sin(angle * 2).abs();
      dy -= jump * (h * 0.12);
      sx = 1.0 - jump * 0.07;
      sy = 1.0 + jump * 0.09;
    } else if (mood == MascotMood.tickled) {
      dx += math.sin(angle * 10) * 2.4;
      tilt += math.sin(angle * 8) * 0.09;
      sx = 1.04 + math.sin(angle * 6) * 0.05;
      sy = 0.96 - math.sin(angle * 6) * 0.05;
    } else if (mood == MascotMood.listening) {
      tilt += 0.09;
      dy += math.sin(angle * 2) * 1.6;
    } else if (mood == MascotMood.hyper) {
      dx += math.sin(angle * 12) * 2.5;
      final bounce = math.sin(angle * 6).abs();
      dy -= bounce * (h * 0.08);
      sx = 1.0 - bounce * 0.06;
      sy = 1.0 + bounce * 0.08;
    } else if (mood == MascotMood.love) {
      final bob = math.sin(angle * 3).abs();
      dy -= bob * (h * 0.06);
      tilt += math.sin(angle * 2) * 0.05;
    } else if (mood == MascotMood.shy) {
      tilt += -0.05;
      sx = 0.96 + math.sin(angle) * 0.02;
      sy = 1.02 - math.sin(angle) * 0.02;
    } else if (mood == MascotMood.dramatic) {
      sx = 1.24 + math.sin(angle) * 0.02;
      sy = 0.66 - math.sin(angle) * 0.02;
      dy = h * 0.14;
    } else if (mood == MascotMood.sleeping) {
      sx = 1.08 + math.sin(angle) * 0.04;
      sy = 0.86 - math.sin(angle) * 0.04;
      dy = h * 0.06;
    } else if (mood == MascotMood.judging || mood == MascotMood.angry) {
      tilt += -0.06 + math.sin(angle) * 0.02;
    } else if (isHovering) {
      dy -= math.sin(angle * 2).abs() * 2.5;
    }

    // Alarm shockwave rings behind mascot
    if (mood == MascotMood.alarm) {
      for (var i = 0; i < 2; i++) {
        final phase = (t * 2 + i * 0.5) % 1.0;
        final ringPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..color = colors.coral.withValues(alpha: (1 - phase) * 0.7);
        canvas.drawCircle(
          Offset(w / 2, h / 2),
          w * (0.34 + phase * 0.18),
          ringPaint,
        );
      }
    }

    // Ground shadow
    final shadowWidth = w * 0.54 * sx;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2 + dx * 0.4, h * 0.91),
        width: shadowWidth.clamp(16.0, w * 0.9),
        height: h * 0.085,
      ),
      Paint()..color = colors.ink.withValues(alpha: 0.14),
    );

    canvas.save();
    canvas.translate(w / 2 + dx, h * 0.54 + dy);
    canvas.rotate(tilt);
    canvas.scale(sx.clamp(0.65, 1.4), sy.clamp(0.6, 1.4));

    final bodyColor = (mood == MascotMood.alarm || mood == MascotMood.angry)
        ? colors.coral
        : colors.blobBody;
    final faceColor = mood == MascotMood.alarm
        ? Colors.white
        : (isDark ? const Color(0xFF141518) : const Color(0xFFFDFCF8));

    final r = w * 0.32;

    // Expressive cartoon arms (drawn behind/beside body)
    _drawArms(canvas, r, angle, bodyColor);

    // Organic flat-bottomed blob silhouette
    final blobPath = Path()
      ..moveTo(-r * 0.88, r * 0.55)
      ..cubicTo(
        -r * 1.08,
        r * 0.05,
        -r * 0.82,
        -r * 0.96,
        0,
        -r * 0.96,
      )
      ..cubicTo(
        r * 0.82,
        -r * 0.96,
        r * 1.08,
        r * 0.05,
        r * 0.88,
        r * 0.55,
      )
      ..quadraticBezierTo(r * 0.82, r * 0.84, 0, r * 0.84)
      ..quadraticBezierTo(-r * 0.82, r * 0.84, -r * 0.88, r * 0.55)
      ..close();

    canvas.drawPath(blobPath, Paint()..color = bodyColor);
    canvas.drawPath(
      blobPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = colors.border,
    );

    // Glossy rim glare on dark-bodied mascot only (tilted along upper-left curve)
    if (!isDark && mood != MascotMood.alarm && mood != MascotMood.angry) {
      canvas.save();
      canvas.translate(-r * 0.45, -r * 0.64);
      canvas.rotate(-0.55);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: r * 0.22,
          height: r * 0.08,
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.22),
      );
      canvas.restore();
    }

    // Little antenna nub on top (leans with gaze!)
    final wobble = math.sin(angle * (mood == MascotMood.alarm ? 7 : 2)) * 3 +
        gaze.dx * 4.5;
    final nubPaint = Paint()
      ..color = colors.border
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(0, -r * 0.95),
      Offset(wobble, -r * 1.19),
      nubPaint,
    );
    final orbRadius = mood == MascotMood.listening
        ? r * (0.12 + math.sin(angle * 4).abs() * 0.04)
        : r * 0.11;
    canvas.drawCircle(
      Offset(wobble, -r * 1.23),
      orbRadius,
      Paint()
        ..color = mood == MascotMood.celebrate || mood == MascotMood.listening
            ? colors.lime
            : colors.butter,
    );
    canvas.drawCircle(
      Offset(wobble, -r * 1.23),
      orbRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = colors.border,
    );

    // Eyes
    final eyeY = -r * 0.12 + gaze.dy * 2.5;
    final eyeSpacing = r * 0.34;
    final eyePaint = Paint()..color = faceColor;
    final pupilPaint = Paint()..color = bodyColor;

    if (mood == MascotMood.sleeping) {
      final sleepPaint = Paint()
        ..color = faceColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round;
      for (final side in [-1.0, 1.0]) {
        final cx = side * eyeSpacing;
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(cx, eyeY),
            width: r * 0.28,
            height: r * 0.16,
          ),
          0.1,
          math.pi - 0.2,
          false,
          sleepPaint,
        );
      }
    } else if (mood == MascotMood.happy) {
      // Cheerful upward happy eye arcs (^ ^)
      final happyPaint = Paint()
        ..color = faceColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round;
      for (final side in [-1.0, 1.0]) {
        final cx = side * eyeSpacing;
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(cx, eyeY + r * 0.04),
            width: r * 0.26,
            height: r * 0.2,
          ),
          math.pi + 0.2,
          math.pi - 0.4,
          false,
          happyPaint,
        );
      }
    } else if (mood == MascotMood.dizzy) {
      // @ @ dizzy spiral eyes!
      for (final side in [-1.0, 1.0]) {
        final cx = side * eyeSpacing;
        _paintBadgeText(
          canvas,
          '@',
          Offset(cx - r * 0.14, eyeY - r * 0.18),
          faceColor,
          size: r * 0.3,
        );
      }
    } else if (mood == MascotMood.angry) {
      // Fierce eyes + sharp V eyebrows
      for (final side in [-1.0, 1.0]) {
        final cx = side * eyeSpacing;
        canvas.drawCircle(Offset(cx, eyeY + 2), r * 0.14, eyePaint);
        canvas.drawCircle(
          Offset(cx + gaze.dx * 2, eyeY + 2),
          r * 0.06,
          pupilPaint,
        );
        canvas.drawLine(
          Offset(cx - side * r * 0.18, eyeY - r * 0.22),
          Offset(cx + side * r * 0.14, eyeY - r * 0.08),
          Paint()
            ..color = faceColor
            ..strokeWidth = 2.8
            ..strokeCap = StrokeCap.round,
        );
      }
    } else if (mood == MascotMood.tickled || mood == MascotMood.laugh) {
      // Squinted > < laughing eyes!
      final laughPaint = Paint()
        ..color = faceColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final leftPath = Path()
        ..moveTo(-eyeSpacing - r * 0.12, eyeY - r * 0.1)
        ..lineTo(-eyeSpacing + r * 0.08, eyeY)
        ..lineTo(-eyeSpacing - r * 0.12, eyeY + r * 0.1);
      final rightPath = Path()
        ..moveTo(eyeSpacing + r * 0.12, eyeY - r * 0.1)
        ..lineTo(eyeSpacing - r * 0.08, eyeY)
        ..lineTo(eyeSpacing + r * 0.12, eyeY + r * 0.1);
      canvas.drawPath(leftPath, laughPaint);
      canvas.drawPath(rightPath, laughPaint);
    } else if (mood == MascotMood.love) {
      // Coral heart eyes!
      final heartPaint = Paint()..color = colors.coral;
      for (final side in [-1.0, 1.0]) {
        final cx = side * eyeSpacing;
        final s = r * 0.14;
        final hp = Path()
          ..moveTo(cx, eyeY + s * 0.85)
          ..cubicTo(
            cx - s * 1.4,
            eyeY + s * 0.1,
            cx - s * 1.2,
            eyeY - s * 1.0,
            cx,
            eyeY - s * 0.3,
          )
          ..cubicTo(
            cx + s * 1.2,
            eyeY - s * 1.0,
            cx + s * 1.4,
            eyeY + s * 0.1,
            cx,
            eyeY + s * 0.85,
          )
          ..close();
        canvas.drawPath(hp, heartPaint);
      }
    } else if (mood == MascotMood.hyper) {
      // Bright starry excited eyes!
      final starPaint = Paint()..color = colors.lime;
      for (final side in [-1.0, 1.0]) {
        final cx = side * eyeSpacing;
        canvas.drawCircle(Offset(cx, eyeY), r * 0.17, eyePaint);
        _paintBadgeText(
          canvas,
          '★',
          Offset(cx - r * 0.12, eyeY - r * 0.15),
          starPaint.color,
          size: r * 0.25,
        );
      }
    } else if (mood == MascotMood.celebrate) {
      final glassW = r * 0.42;
      final glassH = r * 0.24;
      final shadePaint = Paint()..color = colors.lime;
      final framePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = colors.border;

      for (final side in [-1.0, 1.0]) {
        final rect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(side * eyeSpacing, eyeY),
            width: glassW,
            height: glassH,
          ),
          const Radius.circular(4),
        );
        canvas.drawRRect(rect, shadePaint);
        canvas.drawRRect(rect, framePaint);
      }
      canvas.drawLine(
        Offset(-eyeSpacing + glassW / 2, eyeY - 2),
        Offset(eyeSpacing - glassW / 2, eyeY - 2),
        framePaint,
      );
    } else {
      final isBlinking = blinkT > 0.35;
      final eyeRadius = (mood == MascotMood.poked ||
              mood == MascotMood.alarm ||
              mood == MascotMood.listening)
          ? r * 0.175
          : r * 0.145;

      for (final side in [-1.0, 1.0]) {
        final cx = side * eyeSpacing + gaze.dx * 2.2;
        if (isBlinking) {
          canvas.drawLine(
            Offset(cx - eyeRadius, eyeY),
            Offset(cx + eyeRadius, eyeY),
            Paint()
              ..color = faceColor
              ..strokeWidth = 2.5
              ..strokeCap = StrokeCap.round,
          );
        } else {
          canvas.drawCircle(Offset(cx, eyeY), eyeRadius, eyePaint);
          final pupilShiftX = mood == MascotMood.judging
              ? 2.8
              : gaze.dx.clamp(-1.0, 1.0) * (eyeRadius * 0.42);
          final pupilShiftY = mood == MascotMood.listening
              ? 2.0
              : gaze.dy.clamp(-1.0, 1.0) * (eyeRadius * 0.38);
          canvas.drawCircle(
            Offset(cx + pupilShiftX, eyeY + pupilShiftY),
            eyeRadius * 0.44,
            pupilPaint,
          );
          if (mood == MascotMood.judging || mood == MascotMood.dramatic) {
            canvas.drawRect(
              Rect.fromLTWH(
                cx - eyeRadius - 1,
                eyeY - eyeRadius - 1,
                eyeRadius * 2 + 2,
                eyeRadius * 0.95,
              ),
              Paint()..color = bodyColor,
            );
            canvas.drawLine(
              Offset(cx - eyeRadius, eyeY - eyeRadius * 0.05),
              Offset(cx + eyeRadius, eyeY - eyeRadius * 0.05),
              Paint()
                ..color = faceColor
                ..strokeWidth = 2.0
                ..strokeCap = StrokeCap.round,
            );
          }
        }
      }

      if (mood == MascotMood.judging) {
        final browPaint = Paint()
          ..color = faceColor
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round;
        // Left brow flat & skeptical
        canvas.drawLine(
          Offset(-eyeSpacing - r * 0.15 + gaze.dx * 2.2, eyeY - r * 0.24),
          Offset(-eyeSpacing + r * 0.15 + gaze.dx * 2.2, eyeY - r * 0.24),
          browPaint,
        );
        // Right brow raised high
        canvas.drawLine(
          Offset(eyeSpacing - r * 0.15 + gaze.dx * 2.2, eyeY - r * 0.26),
          Offset(eyeSpacing + r * 0.16 + gaze.dx * 2.2, eyeY - r * 0.36),
          browPaint,
        );
      } else if (mood == MascotMood.dramatic) {
        final browPaint = Paint()
          ..color = faceColor
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round;
        for (final side in [-1.0, 1.0]) {
          final cx = side * eyeSpacing + gaze.dx * 2.2;
          canvas.drawLine(
            Offset(cx - side * r * 0.13, eyeY - r * 0.31),
            Offset(cx + side * r * 0.13, eyeY - r * 0.23),
            browPaint,
          );
        }
      } else if (mood != MascotMood.alarm) {
        final browPaint = Paint()
          ..color = faceColor.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round;
        final lift = (mood == MascotMood.poked ||
                mood == MascotMood.listening ||
                isHovering)
            ? r * 0.05
            : 0.0;
        for (final side in [-1.0, 1.0]) {
          final cx = side * eyeSpacing + gaze.dx * 2.2;
          final browPath = Path()
            ..moveTo(cx - r * 0.12, eyeY - r * 0.24 - lift)
            ..quadraticBezierTo(
              cx,
              eyeY - r * 0.31 - lift,
              cx + r * 0.12,
              eyeY - r * 0.24 - lift,
            );
          canvas.drawPath(browPath, browPaint);
        }
      }
    }

    // Rosy coral cheeks when tickled, celebrating, love, shy, happy, laugh, or hovering
    if (mood == MascotMood.tickled ||
        mood == MascotMood.celebrate ||
        mood == MascotMood.love ||
        mood == MascotMood.shy ||
        mood == MascotMood.happy ||
        mood == MascotMood.laugh ||
        isHovering) {
      final cheekPaint = Paint()
        ..color = colors.coral.withValues(
          alpha: (mood == MascotMood.tickled ||
                  mood == MascotMood.love ||
                  mood == MascotMood.shy)
              ? 0.82
              : 0.45,
        );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(-r * 0.56, r * 0.1),
          width: r * 0.22,
          height: r * 0.13,
        ),
        cheekPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(r * 0.56, r * 0.1),
          width: r * 0.22,
          height: r * 0.13,
        ),
        cheekPaint,
      );
    }

    // Mouth
    final mouthPaint = Paint()
      ..color = faceColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final mouthY = r * 0.25 + gaze.dy * 1.5;
    if (mouthOpenForFood) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0, mouthY + 2),
          width: r * 0.3,
          height: r * 0.34,
        ),
        Paint()..color = faceColor,
      );
    } else {
      switch (mood) {
      case MascotMood.alarm:
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, mouthY + 2),
            width: r * 0.36,
            height: r * 0.42,
          ),
          Paint()..color = faceColor,
        );
        break;
      case MascotMood.poked:
        canvas.drawCircle(
          Offset(0, mouthY),
          r * 0.115,
          Paint()..color = faceColor,
        );
        break;
      case MascotMood.tickled:
      case MascotMood.celebrate:
      case MascotMood.hyper:
      case MascotMood.happy:
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(0, mouthY - 2),
            width: r * 0.42,
            height: r * 0.28,
          ),
          0.1,
          math.pi - 0.2,
          false,
          mouthPaint,
        );
        break;
      case MascotMood.laugh:
        // Wide open laughing D-mouth
        final dPath = Path()
          ..moveTo(-r * 0.24, mouthY - 2)
          ..lineTo(r * 0.24, mouthY - 2)
          ..arcToPoint(
            Offset(-r * 0.24, mouthY - 2),
            radius: Radius.circular(r * 0.24),
          )
          ..close();
        canvas.drawPath(dPath, Paint()..color = faceColor);
        break;
      case MascotMood.angry:
        // Jagged gritted angry mouth
        final ang = Path()
          ..moveTo(-r * 0.22, mouthY + 4)
          ..lineTo(-r * 0.1, mouthY - 2)
          ..lineTo(0, mouthY + 4)
          ..lineTo(r * 0.1, mouthY - 2)
          ..lineTo(r * 0.22, mouthY + 4);
        canvas.drawPath(ang, mouthPaint);
        break;
      case MascotMood.dizzy:
        canvas.drawCircle(
          Offset(0, mouthY + 2),
          r * 0.09,
          mouthPaint,
        );
        break;
      case MascotMood.love:
      case MascotMood.shy:
        // Cute cat-smile (:3)
        final cat = Path()
          ..moveTo(-r * 0.18, mouthY)
          ..quadraticBezierTo(-r * 0.09, mouthY + 7, 0, mouthY)
          ..quadraticBezierTo(r * 0.09, mouthY + 7, r * 0.18, mouthY);
        canvas.drawPath(cat, mouthPaint);
        break;
      case MascotMood.listening:
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(r * 0.06, mouthY),
            width: r * 0.16,
            height: r * 0.12,
          ),
          mouthPaint,
        );
        break;
      case MascotMood.dramatic:
        final sq = Path()
          ..moveTo(-r * 0.22, mouthY)
          ..quadraticBezierTo(-r * 0.11, mouthY - 5, 0, mouthY)
          ..quadraticBezierTo(r * 0.11, mouthY + 5, r * 0.22, mouthY);
        canvas.drawPath(sq, mouthPaint);
        break;
      case MascotMood.sleeping:
        canvas.drawCircle(
          Offset(r * 0.05, mouthY),
          r * 0.06,
          Paint()..color = faceColor,
        );
        break;
      case MascotMood.judging:
        canvas.drawLine(
          Offset(-r * 0.2, mouthY + 2),
          Offset(r * 0.2, mouthY - 2),
          mouthPaint,
        );
        break;
      case MascotMood.idle:
        if (isHovering) {
          canvas.drawArc(
            Rect.fromCenter(
              center: Offset(0, mouthY - 2),
              width: r * 0.3,
              height: r * 0.14,
            ),
            0.2,
            math.pi - 0.4,
            false,
            mouthPaint,
          );
        } else {
          canvas.drawLine(
            Offset(-r * 0.18, mouthY),
            Offset(r * 0.18, mouthY),
            mouthPaint,
          );
        }
        break;
      }
    }

    canvas.restore();

    // Floating emotion particles around the mascot
    if (mood == MascotMood.sleeping) {
      final zOffset = (t * 16) % 16;
      _paintBadgeText(
        canvas,
        'z z',
        Offset(w * 0.68, h * 0.15 - zOffset),
        colors.inkMuted.withValues(alpha: 1 - (zOffset / 16)),
      );
    } else if (mood == MascotMood.listening) {
      final bob = math.sin(angle * 3) * 3;
      _paintBadgeText(
        canvas,
        '?',
        Offset(w * 0.78, h * 0.14 + bob),
        colors.coral,
        size: 16,
      );
    } else if (mood == MascotMood.celebrate) {
      final sparkle = math.sin(angle * 4).abs();
      _paintBadgeText(
        canvas,
        '✦',
        Offset(w * 0.77, h * 0.16 - sparkle * 5),
        colors.coral,
        size: 15,
      );
      _paintBadgeText(
        canvas,
        '✦',
        Offset(w * 0.14, h * 0.2 - (1 - sparkle) * 4),
        colors.butter,
        size: 13,
      );
    } else if (mood == MascotMood.love) {
      final bob = math.sin(angle * 3) * 4;
      _paintBadgeText(
        canvas,
        '♥',
        Offset(w * 0.78, h * 0.18 - bob),
        colors.coral,
        size: 16,
      );
      _paintBadgeText(
        canvas,
        '♥',
        Offset(w * 0.14, h * 0.24 + bob),
        colors.coral,
        size: 12,
      );
    } else if (mood == MascotMood.hyper) {
      final zap = math.sin(angle * 6) * 3;
      _paintBadgeText(
        canvas,
        '⚡',
        Offset(w * 0.78, h * 0.15 + zap),
        colors.butter,
        size: 15,
      );
    } else if (mood == MascotMood.laugh) {
      final bob = math.sin(angle * 5).abs() * 5;
      _paintBadgeText(
        canvas,
        'HA!',
        Offset(w * 0.74, h * 0.16 - bob),
        colors.coral,
        size: 13,
      );
    } else if (mood == MascotMood.angry) {
      final pulse = math.sin(angle * 6) * 2;
      _paintBadgeText(
        canvas,
        '💢',
        Offset(w * 0.76, h * 0.14 + pulse),
        colors.coral,
        size: 16,
      );
    } else if (mood == MascotMood.dizzy) {
      _paintBadgeText(
        canvas,
        '✦',
        Offset(w * 0.76, h * 0.15 + math.sin(angle * 6) * 4),
        colors.butter,
        size: 15,
      );
    } else if (mood == MascotMood.alarm) {
      final dropY = (t * 18) % 18;
      canvas.drawCircle(
        Offset(w * 0.83, h * 0.22 + dropY),
        3.4,
        Paint()..color = colors.butter,
      );
    }
  }

  void _drawArms(Canvas canvas, double r, double angle, Color bodyColor) {
    final armPaint = Paint()
      ..color = colors.border
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final handFill = Paint()..color = bodyColor;

    if (mood == MascotMood.celebrate ||
        mood == MascotMood.alarm ||
        mood == MascotMood.hyper ||
        mood == MascotMood.love ||
        mood == MascotMood.happy ||
        mood == MascotMood.laugh) {
      // Both arms waving high!
      final wave = math.sin(angle * (mood == MascotMood.alarm ? 10 : 4)) * 0.28;
      for (final side in [-1.0, 1.0]) {
        final start = Offset(side * r * 0.85, r * 0.12);
        final end = Offset(side * r * (1.22 + wave * side * 0.2), -r * (0.45 + wave));
        canvas.drawLine(start, end, armPaint);
        canvas.drawCircle(end, 3.2, handFill);
      }
    } else if (mood == MascotMood.shy) {
      // Bashful tucked hands near cheeks
      for (final side in [-1.0, 1.0]) {
        canvas.drawLine(
          Offset(side * r * 0.86, r * 0.25),
          Offset(side * r * 0.72, r * 0.08),
          armPaint,
        );
      }
    } else if (mood == MascotMood.tickled) {
      // Flailing giggling arms
      final wig = math.sin(angle * 12) * r * 0.18;
      for (final side in [-1.0, 1.0]) {
        final start = Offset(side * r * 0.88, r * 0.15);
        final end = Offset(side * r * 1.24, r * 0.05 + wig * side);
        canvas.drawLine(start, end, armPaint);
      }
    } else if (mood == MascotMood.listening) {
      // One arm casually down, one cupped up like listening
      canvas.drawLine(
        Offset(-r * 0.88, r * 0.2),
        Offset(-r * 1.12, r * 0.42),
        armPaint,
      );
      canvas.drawLine(
        Offset(r * 0.88, r * 0.1),
        Offset(r * 1.15, -r * 0.25),
        armPaint,
      );
    } else if (mood == MascotMood.judging || mood == MascotMood.angry) {
      // Hands on hips sass
      for (final side in [-1.0, 1.0]) {
        final p = Path()
          ..moveTo(side * r * 0.86, r * 0.12)
          ..lineTo(side * r * 1.16, r * 0.28)
          ..lineTo(side * r * 0.86, r * 0.44);
        canvas.drawPath(p, armPaint);
      }
    } else if (mood == MascotMood.dramatic) {
      // Flopped out puddle arms
      for (final side in [-1.0, 1.0]) {
        canvas.drawLine(
          Offset(side * r * 0.88, r * 0.45),
          Offset(side * r * 1.25, r * 0.65),
          armPaint,
        );
      }
    } else {
      // Friendly wave when hovering, relaxed arms otherwise
      final leftEnd = Offset(-r * 1.08, r * 0.44);
      canvas.drawLine(Offset(-r * 0.88, r * 0.2), leftEnd, armPaint);

      final waveY = isHovering ? -r * 0.3 + math.sin(angle * 5) * r * 0.14 : r * 0.44;
      final rightEnd = Offset(r * (isHovering ? 1.18 : 1.08), waveY);
      canvas.drawLine(Offset(r * 0.88, r * 0.2), rightEnd, armPaint);
    }
  }

  void _paintBadgeText(
    Canvas canvas,
    String text,
    Offset offset,
    Color color, {
    double size = 12,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant BlobMascotPainter oldDelegate) => true;
}
