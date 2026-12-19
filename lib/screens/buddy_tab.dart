import 'package:flutter/material.dart';
import '../models/nudge_models.dart';
import '../state/nudge_controller.dart';
import '../theme/nudge_theme.dart';
import '../widgets/mascot_widget.dart';
import 'slime_playground_page.dart';

class BuddyTab extends StatelessWidget {
  const BuddyTab({
    super.key,
    required this.controller,
    required this.gazeTarget,
  });

  final NudgeController controller;
  final Offset gazeTarget;

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    final s = controller.strings;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 110),
      children: [
        // Launch separate full-screen Slime Playground Page
        GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => SlimePlaygroundPage(controller: controller),
            ),
          ),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: c.lime,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: c.border, width: 1.5),
              boxShadow: [
                BoxShadow(color: c.border, offset: const Offset(0, 3)),
              ],
            ),
            child: Row(
              children: [
                const Text('🫧', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.openPlaygroundTitle,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF151518),
                        ),
                      ),
                      Text(
                        s.openPlaygroundSubtitle,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2B2B30),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.open_in_new_rounded,
                  size: 18,
                  color: Color(0xFF151518),
                ),
              ],
            ),
          ),
        ),

        // Quick Touch Stage
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: c.border, width: 1.5),
            boxShadow: [
              BoxShadow(color: c.border, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: controller.mood == MascotMood.angry
                              ? c.coral
                              : c.butter,
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: c.border, width: 1.2),
                        ),
                        child: Text(
                          s.buddyBadge(controller.mood),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.7,
                            color: controller.mood == MascotMood.angry
                                ? Colors.white
                                : const Color(0xFF151518),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    s.vibeLabel(controller.buddyBond),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.6,
                      color: c.inkMuted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 66,
                    height: 10,
                    padding: const EdgeInsets.all(1.5),
                    decoration: BoxDecoration(
                      color: c.surfaceMuted,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: c.border, width: 1),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: controller.buddyBond / 100.0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: c.lime,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              BuddyArenaMascot(
                mood: controller.mood,
                gazeTarget: gazeTarget,
                emoteTick: controller.buddyEmoteTick,
                flipTick: controller.buddyFlipTick,
                punchTick: controller.buddyPunchTick,
                emoteSymbol: controller.lastEmoteSymbol,
                maxDrag: 52.0,
                onPoke: controller.pokeMascot,
                onDoubleTap: controller.doubleTapMascot,
                onTickle: controller.tickleMascot,
                onSquishRelease: controller.squishReleaseMascot,
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: c.bg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.border, width: 1.2),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    controller.speech,
                    key: ValueKey(controller.speech),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                      color: c.ink,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                s.stageGestureHint,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: c.inkMuted,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),
        Text(
          s.cuteEmotesHeader,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.0,
            color: c.inkMuted,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _emotePill('😊', s.emoteHappy, MascotMood.happy, '😊', c),
            _emotePill('🙂', s.emoteSmile, MascotMood.celebrate, '✨', c),
            _emotePill('😂', s.emoteLaugh, MascotMood.laugh, '😂', c),
            _emotePill('😡', s.emoteAngry, MascotMood.angry, '💢', c),
            _emotePill('😍', s.emoteLove, MascotMood.love, '♥', c),
            _emotePill('😳', s.emoteShy, MascotMood.shy, '🌸', c),
            _emotePill('🤭', s.emoteGiggle, MascotMood.tickled, '😆', c),
            _emotePill('😴', s.emoteSleepy, MascotMood.sleeping, '💤', c),
          ],
        ),
      ],
    );
  }

  Widget _emotePill(
    String emoji,
    String label,
    MascotMood mood,
    String symbol,
    NudgeColors c,
  ) {
    final active = controller.mood == mood;
    return GestureDetector(
      onTap: () => controller.triggerEmote(mood, symbol),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: active ? c.lime : c.surface,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: c.border, width: 1.3),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 13)),
            const SizedBox(width: 5),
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
