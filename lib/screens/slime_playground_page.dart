import 'package:flutter/material.dart';
import '../models/nudge_models.dart';
import '../state/nudge_controller.dart';
import '../theme/nudge_theme.dart';
import '../widgets/confetti_burst.dart';
import '../widgets/slime_sandbox.dart';

class SlimePlaygroundPage extends StatefulWidget {
  const SlimePlaygroundPage({super.key, required this.controller});

  final NudgeController controller;

  @override
  State<SlimePlaygroundPage> createState() => _SlimePlaygroundPageState();
}

class _SlimePlaygroundPageState extends State<SlimePlaygroundPage> {
  HandInteractionMode _handMode = HandInteractionMode.slime;
  final _talkCtrl = TextEditingController();

  @override
  void dispose() {
    _talkCtrl.dispose();
    super.dispose();
  }

  void _sendTalk() {
    final text = _talkCtrl.text.trim();
    if (text.isEmpty) return;
    widget.controller.onUserSayToBuddy(text);
    _talkCtrl.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;

    return AnimatedBuilder(
      animation: ctrl,
      builder: (context, _) {
        final c = context.nudgeColors;

        return Stack(
          children: [
            Scaffold(
              body: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      children: [
                        // Top Bar with Back Arrow
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 10, 16, 6),
                          child: Row(
                            children: [
                              IconButton(
                                tooltip: 'Back',
                                onPressed: () => Navigator.of(context).pop(),
                                icon: Icon(
                                  Icons.arrow_back_rounded,
                                  color: c.ink,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: c.butter,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: c.border,
                                    width: 1.3,
                                  ),
                                ),
                                child: const Text(
                                  'SLIME PLAYGROUND',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.8,
                                    color: Color(0xFF151518),
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: ctrl.mood == MascotMood.angry
                                      ? c.coral
                                      : c.lime,
                                  borderRadius: BorderRadius.circular(99),
                                  border: Border.all(
                                    color: c.border,
                                    width: 1.2,
                                  ),
                                ),
                                child: Text(
                                  ctrl.mood.name.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    color: ctrl.mood == MascotMood.angry
                                        ? Colors.white
                                        : const Color(0xFF151518),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                            children: [
                              // Happiness & Rage Meters
                              Row(
                                children: [
                                  Expanded(
                                    child: _MeterPill(
                                      label: 'HAPPINESS',
                                      value: ctrl.buddyBond,
                                      fill: c.lime,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _MeterPill(
                                      label: 'RAGE METER',
                                      value: ctrl.annoyance,
                                      fill: c.coral,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // Hand Gesture Mode Selector
                              Row(
                                children: [
                                  _handChip(
                                    HandInteractionMode.slime,
                                    '🫧 Slime Pull',
                                    c,
                                  ),
                                  const SizedBox(width: 6),
                                  _handChip(
                                    HandInteractionMode.scratch,
                                    '🐾 Scratch',
                                    c,
                                  ),
                                  const SizedBox(width: 6),
                                  _handChip(
                                    HandInteractionMode.punch,
                                    '🥊 Strike',
                                    c,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // Real 2D Physics Slime + Draggable Toys Sandbox
                              SlimeSandbox(
                                controller: ctrl,
                                handMode: _handMode,
                              ),

                              const SizedBox(height: 16),

                              // Direct Talk / Nag Input (user writes what they want)
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _talkCtrl,
                                      onSubmitted: (_) => _sendTalk(),
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: c.ink,
                                      ),
                                      decoration: InputDecoration(
                                        isDense: true,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 11,
                                        ),
                                        hintText:
                                            'Say or nag something to Nudge...',
                                        hintStyle: TextStyle(
                                          fontSize: 12.5,
                                          color: c.inkMuted,
                                        ),
                                        filled: true,
                                        fillColor: c.surface,
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          borderSide: BorderSide(
                                            color: c.border,
                                            width: 1.3,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          borderSide: BorderSide(
                                            color: c.border,
                                            width: 1.3,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: _sendTalk,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 11,
                                      ),
                                      decoration: BoxDecoration(
                                        color: c.butter,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: c.border,
                                          width: 1.3,
                                        ),
                                      ),
                                      child: const Text(
                                        'Say',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF151518),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 14),
                              Text(
                                'TRY AN EXPRESSION',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.9,
                                  color: c.inkMuted,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 7,
                                runSpacing: 7,
                                children: [
                                  _emotePill(
                                    '😊',
                                    'Happy',
                                    MascotMood.happy,
                                    '😊',
                                    ctrl,
                                    c,
                                  ),
                                  _emotePill(
                                    '🙂',
                                    'Smile',
                                    MascotMood.celebrate,
                                    '✨',
                                    ctrl,
                                    c,
                                  ),
                                  _emotePill(
                                    '😂',
                                    'Laugh',
                                    MascotMood.laugh,
                                    '😂',
                                    ctrl,
                                    c,
                                  ),
                                  _emotePill(
                                    '😡',
                                    'Angry',
                                    MascotMood.angry,
                                    '💢',
                                    ctrl,
                                    c,
                                  ),
                                  _emotePill(
                                    '😍',
                                    'Love',
                                    MascotMood.love,
                                    '♥',
                                    ctrl,
                                    c,
                                  ),
                                  _emotePill(
                                    '😳',
                                    'Shy',
                                    MascotMood.shy,
                                    '🌸',
                                    ctrl,
                                    c,
                                  ),
                                  _emotePill(
                                    '😴',
                                    'Sleepy',
                                    MascotMood.sleeping,
                                    '💤',
                                    ctrl,
                                    c,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: ConfettiOverlay(burstTick: ctrl.confettiTick),
            ),
          ],
        );
      },
    );
  }

  Widget _handChip(
    HandInteractionMode mode,
    String label,
    NudgeColors c,
  ) {
    final active = _handMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _handMode = mode),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? c.ink : c.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.border, width: 1.3),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: active ? c.bg : c.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _emotePill(
    String emoji,
    String label,
    MascotMood mood,
    String symbol,
    NudgeController ctrl,
    NudgeColors c,
  ) {
    final active = ctrl.mood == mood;
    return GestureDetector(
      onTap: () => ctrl.triggerEmote(mood, symbol),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? c.lime : c.surface,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: c.border, width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 13)),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: active ? const Color(0xFF151518) : c.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MeterPill extends StatelessWidget {
  const _MeterPill({
    required this.label,
    required this.value,
    required this.fill,
  });

  final String label;
  final int value;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border, width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.7,
                  color: c.inkMuted,
                ),
              ),
              const Spacer(),
              Text(
                '$value%',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: c.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Container(
            width: double.infinity,
            height: 8,
            padding: const EdgeInsets.all(1.2),
            decoration: BoxDecoration(
              color: c.surfaceMuted,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: c.border, width: 1),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: (value / 100.0).clamp(0.05, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
