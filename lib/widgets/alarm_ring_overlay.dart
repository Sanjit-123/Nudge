import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_strings.dart';
import '../models/nudge_models.dart';
import '../services/nudge_humor.dart';
import '../theme/nudge_theme.dart';
import 'mascot_widget.dart';

class AlarmRingOverlay extends StatefulWidget {
  const AlarmRingOverlay({
    super.key,
    required this.alarm,
    required this.snoozeCount,
    required this.onSnoozeRoast,
    required this.onSnoozeAndClose,
    required this.onDismiss,
    this.strings = const AppStrings(AppLanguage.en),
  });

  final AlarmItem alarm;
  final int snoozeCount;
  final VoidCallback onSnoozeRoast;
  final VoidCallback onSnoozeAndClose;
  final VoidCallback onDismiss;
  final AppStrings strings;

  @override
  State<AlarmRingOverlay> createState() => _AlarmRingOverlayState();
}

class _AlarmRingOverlayState extends State<AlarmRingOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  Timer? _buzzTimer;
  double _dodgeX = 0;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _buzzTimer = Timer.periodic(const Duration(milliseconds: 1400), (_) {
      HapticFeedback.heavyImpact();
    });
  }

  @override
  void dispose() {
    _buzzTimer?.cancel();
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _handleSnoozeTap() {
    if (widget.snoozeCount >= 3) {
      widget.onSnoozeAndClose();
      return;
    }
    setState(() {
      _dodgeX = (widget.snoozeCount.isEven ? 1 : -1) *
          (22.0 + math.Random().nextInt(28));
    });
    widget.onSnoozeRoast();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    final s = widget.strings;
    final roastLine = NudgeHumor.alarmRingLine(
      widget.alarm,
      widget.snoozeCount,
      lang: s.lang,
    );

    return Material(
      color: c.bg,
      child: AnimatedBuilder(
        animation: _pulseCtrl,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.2),
                radius: 1.15,
                colors: [
                  c.coral.withValues(alpha: 0.16 + _pulseCtrl.value * 0.14),
                  c.bg,
                ],
              ),
            ),
            child: child,
          );
        },
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - 48)
                            .clamp(0.0, double.infinity),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: c.coral,
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(color: c.border, width: 1.5),
                            ),
                            child: Text(
                              s.alarmRingingHeader(widget.alarm.roastLevel),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Column(
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  s.formatTime(widget.alarm),
                                  style: TextStyle(
                                    fontSize: 50,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -1.5,
                                    color: c.ink,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.alarm.label,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: c.inkMuted,
                                ),
                              ),
                              const SizedBox(height: 16),
                              const BlobAvatar(
                                mood: MascotMood.alarm,
                                size: 152,
                              ),
                              const SizedBox(height: 14),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: c.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: c.border,
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: c.border,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  child: Text(
                                    roastLine,
                                    key: ValueKey(roastLine),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      height: 1.35,
                                      color: c.ink,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                    Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.elasticOut,
                          transform: Matrix4.translationValues(_dodgeX, 0, 0),
                          child: OutlinedButton(
                            onPressed: _handleSnoozeTap,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: c.butter,
                              foregroundColor: c.ink,
                              side: BorderSide(color: c.border, width: 1.5),
                              padding: EdgeInsets.symmetric(
                                horizontal: widget.snoozeCount >= 2 ? 18 : 28,
                                vertical: widget.snoozeCount >= 2 ? 11 : 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              s.alarmSnoozeButton(widget.snoozeCount),
                              style: TextStyle(
                                fontSize: widget.snoozeCount >= 2 ? 13 : 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: widget.onDismiss,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: c.lime,
                              foregroundColor: const Color(0xFF151518),
                              elevation: 0,
                              side: BorderSide(color: c.border, width: 1.5),
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: Text(
                              s.alarmDismissButton,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
            ),
          ),
        ),
      ),
    );
  }
}
