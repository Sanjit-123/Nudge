import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../models/nudge_models.dart';
import '../services/sound_service.dart';
import '../state/nudge_controller.dart';
import '../theme/nudge_theme.dart';
import 'mascot_widget.dart';

enum HandInteractionMode { slime, scratch, punch }

class SlimeSandbox extends StatefulWidget {
  const SlimeSandbox({
    super.key,
    required this.controller,
    required this.handMode,
  });

  final NudgeController controller;
  final HandInteractionMode handMode;

  @override
  State<SlimeSandbox> createState() => _SlimeSandboxState();
}

class _SlimeSandboxState extends State<SlimeSandbox>
    with TickerProviderStateMixin {
  late final Ticker _physicsTicker;
  late final AnimationController _loopCtrl;
  late final AnimationController _pokeCtrl;
  late final AnimationController _flipCtrl;
  late final AnimationController _punchCtrl;

  // 2D physics state relative to arena center
  Offset _pos = Offset.zero;
  Offset _vel = Offset.zero;
  Offset _stretch = Offset.zero;
  bool _isGrabbing = false;
  Size _arenaSize = const Size(340, 290);

  // Gaze & toy-tracking state
  Offset _gaze = Offset.zero;
  String? _hoveringToyId;
  Offset? _hoveringToyLocalPos;
  int _toyTick = 0;

  // Scratch trails & comic impact bursts
  final List<_StrokePoint> _scratchTrail = [];
  final List<_ImpactBurst> _bursts = [];
  double _scratchDistance = 0;
  DateTime _lastScratchTrigger = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastToyContinuousTrigger = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _loopCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2100),
    )..repeat();
    _pokeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _flipCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
    _punchCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );

    _physicsTicker = createTicker(_onPhysicsTick)..start();
  }

  void _onPhysicsTick(Duration elapsed) {
    if (!mounted) return;
    const dt = 1 / 60.0;

    // Fade scratch trail & impact bursts
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    _scratchTrail.removeWhere((p) => nowMs - p.createdMs > 450);
    _bursts.removeWhere((b) => nowMs - b.createdMs > 620);

    if (!_isGrabbing) {
      // Spring-damper pull back to arena center
      const stiffness = 26.0;
      const damping = 5.4;
      final force = -_pos * stiffness - _vel * damping;
      _vel += force * dt;
      _pos += _vel * dt;

      // Elastic snap-back for slime stretch
      _stretch = Offset.lerp(_stretch, Offset.zero, 0.22)!;

      // Bounce off arena walls!
      final maxX = (_arenaSize.width / 2 - 72).clamp(40.0, 200.0);
      final maxY = (_arenaSize.height / 2 - 72).clamp(35.0, 180.0);
      var hitWall = false;
      if (_pos.dx.abs() > maxX) {
        _pos = Offset(_pos.dx.sign * maxX, _pos.dy);
        _vel = Offset(-_vel.dx * 0.65, _vel.dy);
        hitWall = true;
      }
      if (_pos.dy.abs() > maxY) {
        _pos = Offset(_pos.dx, _pos.dy.sign * maxY);
        _vel = Offset(_vel.dx, -_vel.dy * 0.65);
        hitWall = true;
      }
      if (hitWall && _vel.distance > 180) {
        _pokeCtrl.forward(from: 0);
        SoundService.instance.play(SoundEffect.slime, volume: 0.55);
        _spawnBurst(
          Offset(_arenaSize.width / 2, _arenaSize.height / 2) + _pos,
          'BOING!',
          const Color(0xFFFFE566),
        );
      }

      if (_pos.distance < 0.4 && _vel.distance < 0.5) {
        _pos = Offset.zero;
        _vel = Offset.zero;
      }
    }

    if (mounted) setState(() {});
  }

  void _spawnBurst(Offset center, String label, Color color) {
    _bursts.add(
      _ImpactBurst(
        center: center,
        label: label,
        color: color,
        createdMs: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  void _updateGazeFromLocal(Offset localPos) {
    final blobCenter =
        Offset(_arenaSize.width / 2, _arenaSize.height / 2) + _pos;
    final dx = ((localPos.dx - blobCenter.dx) / 110.0).clamp(-1.0, 1.0);
    final dy = ((localPos.dy - blobCenter.dy) / 110.0).clamp(-1.0, 1.0);
    _gaze = Offset(dx, dy);
  }

  void _handleArenaTapDown(TapDownDetails details) {
    final local = details.localPosition;
    _updateGazeFromLocal(local);

    if (widget.handMode == HandInteractionMode.punch) {
      final blobCenter =
          Offset(_arenaSize.width / 2, _arenaSize.height / 2) + _pos;
      var knockDir = blobCenter - local;
      if (knockDir.distance < 4) {
        knockDir = Offset(
          (math.Random().nextDouble() - 0.5) * 2,
          -0.6,
        );
      }
      knockDir = knockDir / knockDir.distance;
      _vel += knockDir * 440;
      _stretch = -knockDir * 24;
      _punchCtrl.forward(from: 0);
      _pokeCtrl.forward(from: 0);
      _spawnBurst(
        local,
        _bursts.length.isEven ? 'POW!' : 'SMACK!',
        const Color(0xFFFF5A36),
      );
      widget.controller.performBuddyAction('punch');
    } else if (widget.handMode == HandInteractionMode.scratch) {
      _scratchTrail.add(
        _StrokePoint(local, DateTime.now().millisecondsSinceEpoch),
      );
      _spawnBurst(local, 'SCRITCH!', const Color(0xFFBDF24A));
      widget.controller.performBuddyAction('scratch');
    } else {
      _pokeCtrl.forward(from: 0);
      widget.controller.pokeMascot();
    }
  }

  void _handlePanStart(DragStartDetails details) {
    _isGrabbing = true;
    _vel = Offset.zero;
    _updateGazeFromLocal(details.localPosition);
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    final local = details.localPosition;
    _updateGazeFromLocal(local);

    if (widget.handMode == HandInteractionMode.scratch) {
      _scratchTrail.add(
        _StrokePoint(local, DateTime.now().millisecondsSinceEpoch),
      );
      _scratchDistance += details.delta.distance;
      _stretch = Offset(
        (_stretch.dx + details.delta.dx * 0.35).clamp(-18.0, 18.0),
        (_stretch.dy + details.delta.dy * 0.35).clamp(-14.0, 14.0),
      );
      final now = DateTime.now();
      if (_scratchDistance > 55 &&
          now.difference(_lastScratchTrigger).inMilliseconds > 650) {
        _scratchDistance = 0;
        _lastScratchTrigger = now;
        _spawnBurst(local, 'PURR~', const Color(0xFFBDF24A));
        widget.controller.performBuddyAction('scratch');
      }
      return;
    }

    if (widget.handMode == HandInteractionMode.punch) {
      // Fast swipe slap!
      if (details.delta.distance > 18) {
        final dir = details.delta / details.delta.distance;
        _vel += dir * 320;
        _stretch = dir * 28;
        _punchCtrl.forward(from: 0);
        _spawnBurst(local, 'WHACK!', const Color(0xFFFF5A36));
        final now = DateTime.now();
        if (now.difference(_lastScratchTrigger).inMilliseconds > 450) {
          _lastScratchTrigger = now;
          widget.controller.performBuddyAction('punch');
        }
      }
      return;
    }

    // Slime knead & stretch mode
    final maxX = (_arenaSize.width / 2 - 52).clamp(40.0, 220.0);
    final maxY = (_arenaSize.height / 2 - 52).clamp(35.0, 190.0);
    _pos = Offset(
      (_pos.dx + details.delta.dx * 0.65).clamp(-maxX, maxX),
      (_pos.dy + details.delta.dy * 0.65).clamp(-maxY, maxY),
    );
    _stretch = Offset(
      (_stretch.dx + details.delta.dx * 0.75).clamp(-64.0, 64.0),
      (_stretch.dy + details.delta.dy * 0.75).clamp(-54.0, 54.0),
    );
  }

  void _handlePanEnd(DragEndDetails details) {
    _isGrabbing = false;
    _scratchDistance = 0;

    if (widget.handMode == HandInteractionMode.slime) {
      final v = details.velocity.pixelsPerSecond;
      if (v.distance > 420) {
        _vel = Offset(
          v.dx.clamp(-950.0, 950.0),
          v.dy.clamp(-950.0, 950.0),
        );
        widget.controller.performBuddyAction('fling');
      } else if (_stretch.distance > 18) {
        _pokeCtrl.forward(from: 0);
        widget.controller.performBuddyAction('slime');
      }
    }
  }

  void _handleToyHover(String toyId, Offset globalPos) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final local = box.globalToLocal(globalPos);
    _hoveringToyId = toyId;
    _hoveringToyLocalPos = local;
    _updateGazeFromLocal(local);

    final blobCenter =
        Offset(_arenaSize.width / 2, _arenaSize.height / 2) + _pos;
    final dist = (local - blobCenter).distance;
    final now = DateTime.now();

    if (dist < 85 &&
        now.difference(_lastToyContinuousTrigger).inMilliseconds > 550) {
      if (toyId == 'feather') {
        _lastToyContinuousTrigger = now;
        _toyTick++;
        _pokeCtrl.forward(from: 0);
        _spawnBurst(local, 'HEHE!', const Color(0xFFBDF24A));
        widget.controller.performBuddyAction('tickle');
      } else if (toyId == 'naghorn') {
        _lastToyContinuousTrigger = now;
        _toyTick++;
        _pokeCtrl.forward(from: 0);
        _spawnBurst(local, 'BLAH!', const Color(0xFFFFE566));
        widget.controller.performBuddyAction('nag');
      }
    }
  }

  void _handleToyDropped(String toyId, Offset globalPos) {
    final box = context.findRenderObject() as RenderBox?;
    final local = box?.globalToLocal(globalPos) ??
        Offset(_arenaSize.width / 2, _arenaSize.height / 2);
    _hoveringToyId = null;
    _hoveringToyLocalPos = null;
    _toyTick++;
    _pokeCtrl.forward(from: 0);

    switch (toyId) {
      case 'cookie':
        _spawnBurst(local, 'CRONCH!', const Color(0xFFBDF24A));
        widget.controller.performBuddyAction('snack');
        break;
      case 'coffee':
        _spawnBurst(local, 'SLURP!', const Color(0xFFFFE566));
        widget.controller.performBuddyAction('coffee');
        break;
      case 'glove':
        final blobCenter =
            Offset(_arenaSize.width / 2, _arenaSize.height / 2) + _pos;
        var dir = blobCenter - local;
        dir = dir.distance < 4 ? const Offset(1, -0.4) : dir / dir.distance;
        _vel += dir * 520;
        _punchCtrl.forward(from: 0);
        _spawnBurst(local, 'KO POW!', const Color(0xFFFF5A36));
        widget.controller.performBuddyAction('punch');
        break;
      case 'feather':
        _spawnBurst(local, 'TICKLE!', const Color(0xFFBDF24A));
        widget.controller.performBuddyAction('tickle');
        break;
      case 'naghorn':
        _spawnBurst(local, 'NAG!!', const Color(0xFFFFE566));
        widget.controller.performBuddyAction('nag');
        break;
      case 'ice':
        _spawnBurst(local, 'BRRR ❄', const Color(0xFF9BE7FF));
        widget.controller.performBuddyAction('ice');
        break;
    }
  }

  @override
  void dispose() {
    _physicsTicker.dispose();
    _loopCtrl.dispose();
    _pokeCtrl.dispose();
    _flipCtrl.dispose();
    _punchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    final ctrl = widget.controller;

    final blobCenter =
        Offset(_arenaSize.width / 2, _arenaSize.height / 2) + _pos;
    final foodNearMouth = (_hoveringToyId == 'cookie' ||
            _hoveringToyId == 'coffee') &&
        _hoveringToyLocalPos != null &&
        (_hoveringToyLocalPos! - blobCenter).distance < 110;

    return Column(
      children: [
        // Interactive 2D Physics Toy Arena
        DragTarget<String>(
          onWillAcceptWithDetails: (_) => true,
          onMove: (details) => _handleToyHover(details.data, details.offset),
          onLeave: (_) {
            _hoveringToyId = null;
            _hoveringToyLocalPos = null;
          },
          onAcceptWithDetails: (details) =>
              _handleToyDropped(details.data, details.offset),
          builder: (context, candidateData, _) {
            final toyOver = candidateData.isNotEmpty;
            return LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                const h = 290.0;
                _arenaSize = Size(w, h);

                return MouseRegion(
                  onHover: (e) {
                    if (!_isGrabbing && _hoveringToyId == null) {
                      _updateGazeFromLocal(e.localPosition);
                    }
                  },
                  child: GestureDetector(
                    onTapDown: _handleArenaTapDown,
                    onDoubleTap: widget.handMode == HandInteractionMode.slime
                        ? () {
                            _flipCtrl.forward(from: 0);
                            ctrl.performBuddyAction('flip');
                          }
                        : null,
                    onLongPress: () {
                      _pokeCtrl.forward(from: 0);
                      ctrl.tickleMascot();
                    },
                    onPanStart: _handlePanStart,
                    onPanUpdate: _handlePanUpdate,
                    onPanEnd: _handlePanEnd,
                    onPanCancel: () => _isGrabbing = false,
                    child: Container(
                      width: double.infinity,
                      height: h,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: toyOver
                              ? c.lime
                              : (ctrl.mood == MascotMood.angry
                                  ? c.coral
                                  : c.border),
                          width: toyOver || ctrl.mood == MascotMood.angry
                              ? 2.2
                              : 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: c.border,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          // Subtle grid & slime tether + trails
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _ArenaEffectsPainter(
                                center: Offset(w / 2, h / 2),
                                blobPos: _pos,
                                stretch: _stretch,
                                isGrabbing: _isGrabbing,
                                scratchTrail: _scratchTrail,
                                bursts: _bursts,
                                colors: c,
                              ),
                            ),
                          ),

                          // Movable Physics Blob Character
                          Positioned(
                            left: w / 2 + _pos.dx - 88,
                            top: h / 2 + _pos.dy - 88,
                            child: CustomPaint(
                              size: const Size(176, 176),
                              painter: BlobMascotPainter(
                                mood: ctrl.mood,
                                t: _loopCtrl.value,
                                pokeT: _pokeCtrl.value,
                                flipT: _flipCtrl.value,
                                punchT: _punchCtrl.value,
                                blinkT: 0,
                                gaze: _gaze,
                                dragOffset: _stretch,
                                isHovering: _isGrabbing || toyOver,
                                mouthOpenForFood: foodNearMouth,
                                colors: c,
                                isDark: Theme.of(context).brightness ==
                                    Brightness.dark,
                              ),
                            ),
                          ),

                          // Top-left live gesture hint
                          Positioned(
                            left: 12,
                            top: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: c.bg.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(color: c.border, width: 1),
                              ),
                              child: Text(
                                _modeHint(widget.handMode, _toyTick),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: c.inkMuted,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),

        const SizedBox(height: 10),

        // Speech reaction bar
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.border, width: 1.4),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: Text(
              ctrl.speech,
              key: ValueKey(ctrl.speech),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: c.ink,
              ),
            ),
          ),
        ),

        const SizedBox(height: 14),

        // Draggable Toy Tray!
        Row(
          children: [
            Text(
              'DRAG TOYS ONTO THE BLOB',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.9,
                color: c.inkMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const [
            _DraggableToy(id: 'cookie', emoji: '🍪', label: 'Cookie'),
            _DraggableToy(id: 'coffee', emoji: '☕', label: 'Espresso'),
            _DraggableToy(id: 'feather', emoji: '🪶', label: 'Feather'),
            _DraggableToy(id: 'glove', emoji: '🥊', label: 'Punch'),
            _DraggableToy(id: 'naghorn', emoji: '📢', label: 'Nag'),
            _DraggableToy(id: 'ice', emoji: '🧊', label: 'Chill'),
          ],
        ),
      ],
    );
  }

  String _modeHint(HandInteractionMode mode, int _) {
    switch (mode) {
      case HandInteractionMode.slime:
        return 'SLIME HANDS • Pull, knead, or fling off walls';
      case HandInteractionMode.scratch:
        return 'SCRATCH HANDS • Rub back & forth to pet';
      case HandInteractionMode.punch:
        return 'STRIKE HANDS • Tap or swipe fast to bonk';
    }
  }
}

class _DraggableToy extends StatelessWidget {
  const _DraggableToy({
    required this.id,
    required this.emoji,
    required this.label,
  });

  final String id;
  final String emoji;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border, width: 1.4),
        boxShadow: [
          BoxShadow(color: c.border, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: c.ink,
            ),
          ),
        ],
      ),
    );

    return Draggable<String>(
      data: id,
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(
          scale: 1.45,
          child: Text(emoji, style: const TextStyle(fontSize: 32)),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: pill),
      child: pill,
    );
  }
}

class _StrokePoint {
  const _StrokePoint(this.offset, this.createdMs);
  final Offset offset;
  final int createdMs;
}

class _ImpactBurst {
  const _ImpactBurst({
    required this.center,
    required this.label,
    required this.color,
    required this.createdMs,
  });
  final Offset center;
  final String label;
  final Color color;
  final int createdMs;
}

class _ArenaEffectsPainter extends CustomPainter {
  _ArenaEffectsPainter({
    required this.center,
    required this.blobPos,
    required this.stretch,
    required this.isGrabbing,
    required this.scratchTrail,
    required this.bursts,
    required this.colors,
  });

  final Offset center;
  final Offset blobPos;
  final Offset stretch;
  final bool isGrabbing;
  final List<_StrokePoint> scratchTrail;
  final List<_ImpactBurst> bursts;
  final NudgeColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    // Minimalist dot-grid background so movement & flings feel spatial
    final dotPaint = Paint()..color = colors.inkMuted.withValues(alpha: 0.16);
    for (var x = 20.0; x < size.width; x += 26) {
      for (var y = 20.0; y < size.height; y += 26) {
        canvas.drawCircle(Offset(x, y), 1.2, dotPaint);
      }
    }

    // Gooey slime stretch tether when grabbing/pulling!
    if (isGrabbing && (blobPos.distance > 14 || stretch.distance > 14)) {
      final target = center + blobPos;
      final slimePaint = Paint()
        ..color = colors.blobBody.withValues(alpha: 0.22)
        ..strokeWidth = (22.0 - (blobPos.distance / 12)).clamp(5.0, 22.0)
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(center, target, slimePaint);
    }

    // Scratch / pet finger trails
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    for (var i = 1; i < scratchTrail.length; i++) {
      final p0 = scratchTrail[i - 1];
      final p1 = scratchTrail[i];
      if ((p1.offset - p0.offset).distance > 65) continue;
      final age = ((nowMs - p1.createdMs) / 450.0).clamp(0.0, 1.0);
      canvas.drawLine(
        p0.offset,
        p1.offset,
        Paint()
          ..color = colors.lime.withValues(alpha: (1 - age) * 0.9)
          ..strokeWidth = 5 * (1 - age) + 1.5
          ..strokeCap = StrokeCap.round,
      );
    }

    // Comic impact starbursts (POW!, BONK!, CRONCH!, PURR~)
    for (final b in bursts) {
      final p = ((nowMs - b.createdMs) / 620.0).clamp(0.0, 1.0);
      final alpha = (1.0 - Curves.easeIn.transform(p)).clamp(0.0, 1.0);
      final radius = 16.0 + p * 30.0;

      // Shockwave ring
      canvas.drawCircle(
        b.center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 * alpha
          ..color = b.color.withValues(alpha: alpha),
      );

      // Jagged comic star
      final star = Path();
      const spikes = 8;
      for (var i = 0; i < spikes * 2; i++) {
        final r = i.isEven ? 26.0 : 14.0;
        final a = (i * math.pi) / spikes;
        final pt = b.center + Offset(math.cos(a) * r, math.sin(a) * r);
        if (i == 0) {
          star.moveTo(pt.dx, pt.dy);
        } else {
          star.lineTo(pt.dx, pt.dy);
        }
      }
      star.close();
      canvas.drawPath(
        star,
        Paint()..color = b.color.withValues(alpha: alpha * 0.9),
      );

      final tp = TextPainter(
        text: TextSpan(
          text: b.label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            color: colors.ink.withValues(alpha: alpha),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        b.center - Offset(tp.width / 2, tp.height / 2 + p * 18),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ArenaEffectsPainter oldDelegate) => true;
}
