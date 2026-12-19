import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/nudge_models.dart';
import '../state/nudge_controller.dart';
import '../theme/nudge_theme.dart';

Future<void> showAddItemSheet(
  BuildContext context,
  NudgeController controller, {
  int initialTab = 0, // 0: Todo, 1: Reminder, 2: Alarm
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _QuickAddSheet(
      controller: controller,
      initialTab: initialTab,
    ),
  );
}

class _QuickAddSheet extends StatefulWidget {
  const _QuickAddSheet({
    required this.controller,
    required this.initialTab,
  });

  final NudgeController controller;
  final int initialTab;

  @override
  State<_QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<_QuickAddSheet> {
  late int _tab;
  final _textCtrl = TextEditingController();

  // Todo options
  TodoPriority _priority = TodoPriority.normal;

  // Reminder options
  int _presetMinutes = 15;
  TimeOfDay? _customReminderTime;

  // Alarm options
  TimeOfDay _alarmTime = const TimeOfDay(hour: 7, minute: 30);
  final Set<int> _repeatDays = {1, 2, 3, 4, 5};
  RoastLevel _roastLevel = RoastLevel.sarcastic;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab.clamp(0, 2);
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final s = widget.controller.strings;
    final text = _textCtrl.text.trim();
    if (_tab == 0) {
      if (text.isEmpty) return;
      widget.controller.addTodo(text, priority: _priority);
    } else if (_tab == 1) {
      final title = text.isEmpty ? s.defaultReminderTitle : text;
      late DateTime when;
      if (_customReminderTime != null) {
        final now = DateTime.now();
        when = DateTime(
          now.year,
          now.month,
          now.day,
          _customReminderTime!.hour,
          _customReminderTime!.minute,
        );
        if (!when.isAfter(now)) {
          when = when.add(const Duration(days: 1));
        }
      } else {
        when = DateTime.now().add(Duration(minutes: _presetMinutes));
      }
      widget.controller.addReminder(title, when);
    } else {
      widget.controller.addAlarm(
        hour: _alarmTime.hour,
        minute: _alarmTime.minute,
        label: text.isEmpty ? s.defaultAlarmLabel : text,
        repeatDays: Set<int>.from(_repeatDays),
        roastLevel: _roastLevel,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    final s = widget.controller.strings;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 0, 12, bottomInset + 12),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _tabChip(0, s.tabTodo, c),
                const SizedBox(width: 8),
                _tabChip(1, s.tabReminder, c),
                const SizedBox(width: 8),
                _tabChip(2, s.tabAlarm, c),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _textCtrl,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                hintText: s.quickAddHint(_tab),
                filled: true,
                fillColor: c.bg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: c.border, width: 1.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: c.border, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: c.coral, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (_tab == 0) _buildTodoOptions(c, s),
            if (_tab == 1) _buildReminderOptions(c, s),
            if (_tab == 2) _buildAlarmOptions(c, s),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.lime,
                  foregroundColor: const Color(0xFF151518),
                  elevation: 0,
                  side: BorderSide(color: c.border, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  s.quickAddSubmit(_tab),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabChip(int idx, String label, NudgeColors c) {
    final selected = _tab == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = idx),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? c.ink : c.surfaceMuted,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.border, width: 1.2),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: selected ? c.bg : c.ink,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTodoOptions(NudgeColors c, AppStrings s) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: TodoPriority.values.map((p) {
        final selected = _priority == p;
        return ChoiceChip(
          label: Text(s.priorityLabel(p)),
          selected: selected,
          onSelected: (_) => setState(() => _priority = p),
          selectedColor: p == TodoPriority.high ? c.coral : c.butter,
          labelStyle: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: selected && p == TodoPriority.high
                ? Colors.white
                : c.ink,
          ),
          side: BorderSide(color: c.border),
        );
      }).toList(),
    );
  }

  Widget _buildReminderOptions(NudgeColors c, AppStrings s) {
    const presets = [1, 10, 30, 60];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ...presets.map((mins) {
          final selected =
              _customReminderTime == null && _presetMinutes == mins;
          return ChoiceChip(
            label: Text(s.reminderPresetChip(mins)),
            selected: selected,
            onSelected: (_) => setState(() {
              _customReminderTime = null;
              _presetMinutes = mins;
            }),
            selectedColor: c.butter,
            side: BorderSide(color: c.border),
          );
        }),
        ActionChip(
          label: Text(
            _customReminderTime != null
                ? s.formatTimeOfDay(_customReminderTime!)
                : s.pickTime,
          ),
          onPressed: () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.now(),
            );
            if (picked != null) {
              setState(() => _customReminderTime = picked);
            }
          },
          backgroundColor:
              _customReminderTime != null ? c.butter : c.surfaceMuted,
          side: BorderSide(color: c.border),
        ),
      ],
    );
  }

  Widget _buildAlarmOptions(NudgeColors c, AppStrings s) {
    final days = s.dayLetters;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: _alarmTime,
                );
                if (picked != null) setState(() => _alarmTime = picked);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: c.butter,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.border, width: 1.5),
                ),
                child: Text(
                  s.formatTimeOfDay(_alarmTime),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF151518),
                  ),
                ),
              ),
            ),
            const Spacer(),
            DropdownButton<RoastLevel>(
              value: _roastLevel,
              underline: const SizedBox.shrink(),
              items: RoastLevel.values
                  .map(
                    (r) => DropdownMenuItem(
                      value: r,
                      child: Text(
                        s.roastOption(r),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _roastLevel = val);
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(7, (i) {
            final day = i + 1;
            final active = _repeatDays.contains(day);
            return GestureDetector(
              onTap: () => setState(() {
                if (active) {
                  _repeatDays.remove(day);
                } else {
                  _repeatDays.add(day);
                }
              }),
              child: Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? c.ink : c.surfaceMuted,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.border),
                ),
                child: Text(
                  days[i],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: active ? c.bg : c.ink,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
