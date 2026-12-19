import 'package:flutter/material.dart';
import '../models/nudge_models.dart';
import '../state/nudge_controller.dart';
import '../theme/nudge_theme.dart';
import '../widgets/mascot_widget.dart';

class LanguagePickerScreen extends StatefulWidget {
  const LanguagePickerScreen({super.key, required this.controller});

  final NudgeController controller;

  @override
  State<LanguagePickerScreen> createState() => _LanguagePickerScreenState();
}

class _LanguagePickerScreenState extends State<LanguagePickerScreen> {
  MascotMood _previewMood = MascotMood.idle;

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: c.ink,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'NUDGE.  •  நட்ஜ்.',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                        color: c.bg,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 20,
                    ),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: c.border, width: 1.6),
                      boxShadow: [
                        BoxShadow(color: c.border, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _previewMood = _previewMood == MascotMood.idle
                                  ? MascotMood.happy
                                  : MascotMood.idle;
                            });
                          },
                          child: BlobAvatar(mood: _previewMood, size: 112),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'உங்கள் மொழியைத் தேர்ந்தெடுக்கவும்',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: c.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Choose Your Language',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: c.inkMuted,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: c.bg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: c.border, width: 1.2),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'எந்த மொழியில உன் சோம்பேறித்தனத்தை கலாய்க்கட்டும்?',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: c.ink,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Pick how I roast your procrastination.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: c.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  _LanguageOptionCard(
                    key: const ValueKey('lang_pick_ta'),
                    flagEmoji: '🇮🇳',
                    title: 'தமிழ் (Tamil)',
                    subtitle: 'நக்கல், நையாண்டி, அலாரம் & முழுத் தமிழ் உதவியாளர்',
                    badge: 'தமிழ்',
                    accent: c.lime,
                    onTap: () => widget.controller.setLanguage(
                      AppLanguage.ta,
                      isInitialChoice: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _LanguageOptionCard(
                    key: const ValueKey('lang_pick_en'),
                    flagEmoji: '🌐',
                    title: 'English',
                    subtitle: 'Deadpan humor, smart nudges, alarms & slime buddy',
                    badge: 'EN',
                    accent: c.butter,
                    onTap: () => widget.controller.setLanguage(
                      AppLanguage.en,
                      isInitialChoice: true,
                    ),
                  ),

                  const SizedBox(height: 16),
                  Text(
                    'அமைப்புகளில் எப்போது வேண்டுமானாலும் மாற்றலாம் • Switch anytime in Settings',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: c.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageOptionCard extends StatelessWidget {
  const _LanguageOptionCard({
    super.key,
    required this.flagEmoji,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.accent,
    required this.onTap,
  });

  final String flagEmoji;
  final String title;
  final String subtitle;
  final String badge;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: c.border, width: 1.6),
          boxShadow: [
            BoxShadow(color: c.border, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.border, width: 1.4),
              ),
              child: Text(
                badge,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF151518),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                      color: c.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.arrow_forward_rounded, color: c.ink, size: 22),
          ],
        ),
      ),
    );
  }
}
