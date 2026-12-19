import 'package:flutter/material.dart';
import '../models/nudge_models.dart';
import '../state/nudge_controller.dart';
import '../theme/nudge_theme.dart';
import 'widget_preview_sheet.dart';

Future<void> showSettingsSheet(
  BuildContext context,
  NudgeController controller,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _SettingsSheet(controller: controller),
  );
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet({required this.controller});

  final NudgeController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    const intervals = [15, 30, 45, 60, 90];

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final s = controller.strings;
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 32, 12, 12),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: c.border, width: 1.5),
              boxShadow: [
                BoxShadow(color: c.border, offset: const Offset(0, 4)),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: c.butter,
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: c.border, width: 1.2),
                        ),
                        child: Text(
                          s.settingsHeader,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                            color: Color(0xFF151518),
                          ),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close_rounded, color: c.ink),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Language Switcher Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: c.bg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: c.border, width: 1.3),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.languageSettingTitle,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: c.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          s.languageSettingSubtitle,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: c.inkMuted,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _LanguageChip(
                                label: 'English',
                                selected:
                                    controller.language == AppLanguage.en,
                                accent: c.butter,
                                onTap: () =>
                                    controller.setLanguage(AppLanguage.en),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _LanguageChip(
                                label: 'தமிழ் (Tamil)',
                                selected:
                                    controller.language == AppLanguage.ta,
                                accent: c.lime,
                                onTap: () =>
                                    controller.setLanguage(AppLanguage.ta),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  _SettingToggleCard(
                    title: s.soundSettingTitle,
                    subtitle: s.soundSettingSubtitle,
                    value: controller.soundEnabled,
                    onChanged: controller.setSoundEnabled,
                    accent: c.butter,
                  ),
                  const SizedBox(height: 10),

                  _SettingToggleCard(
                    title: s.autoSuggestionsTitle,
                    subtitle: s.autoSuggestionsSubtitle,
                    value: controller.autoSuggestionsEnabled,
                    onChanged: controller.setAutoSuggestionsEnabled,
                    accent: c.lime,
                  ),
                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: c.bg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: c.border, width: 1.3),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.seqRemindersTitle,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: c.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    s.seqRemindersSubtitle,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                      color: c.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            _MiniSwitch(
                              value: controller.sequentialRemindersEnabled,
                              onChanged: controller.setSequentialRemindersEnabled,
                              activeColor: c.lime,
                            ),
                          ],
                        ),
                        if (controller.sequentialRemindersEnabled) ...[
                          const SizedBox(height: 12),
                          Text(
                            s.intervalHeader,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7,
                              color: c.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: intervals.map((mins) {
                              final selected =
                                  controller.sequentialIntervalMinutes == mins;
                              return GestureDetector(
                                onTap: () =>
                                    controller.setSequentialIntervalMinutes(mins),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected ? c.butter : c.surface,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: c.border,
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Text(
                                    s.intervalChip(mins),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: selected
                                          ? const Color(0xFF151518)
                                          : c.ink,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: controller.resetSequentialReminders,
                              style: OutlinedButton.styleFrom(
                                backgroundColor: c.surface,
                                foregroundColor: c.ink,
                                side: BorderSide(color: c.border, width: 1.2),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                s.restartSeqBtn,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  _SettingToggleCard(
                    title: s.sassSettingTitle,
                    subtitle: s.sassSettingSubtitle,
                    value: controller.mascotSassEnabled,
                    onChanged: controller.setMascotSassEnabled,
                    accent: c.butter,
                  ),
                  const SizedBox(height: 10),

                  _SettingToggleCard(
                    title: s.darkModeTitle,
                    subtitle: s.darkModeSubtitle,
                    value: controller.isDarkMode,
                    onChanged: (_) => controller.toggleDarkMode(),
                    accent: c.coral,
                  ),
                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        showWidgetPreviewSheet(context, controller);
                      },
                      icon: const Icon(Icons.widgets_outlined, size: 18),
                      label: Text(
                        s.previewWidgetsBtn,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: c.ink,
                        backgroundColor: c.surfaceMuted,
                        side: BorderSide(color: c.border, width: 1.2),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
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
  }
}

class _SettingToggleCard extends StatelessWidget {
  const _SettingToggleCard({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    required this.accent,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.border, width: 1.3),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: c.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: c.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            _MiniSwitch(
              value: value,
              onChanged: onChanged,
              activeColor: accent,
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? accent : c.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: c.border,
            width: selected ? 1.6 : 1.2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w900,
            color: selected ? const Color(0xFF151518) : c.ink,
          ),
        ),
      ),
    );
  }
}

class _MiniSwitch extends StatelessWidget {
  const _MiniSwitch({
    required this.value,
    required this.onChanged,
    required this.activeColor,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutBack,
        width: 50,
        height: 28,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? activeColor : c.surfaceMuted,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: c.border, width: 1.4),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutBack,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 19,
            height: 19,
            decoration: BoxDecoration(
              color: c.ink,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
