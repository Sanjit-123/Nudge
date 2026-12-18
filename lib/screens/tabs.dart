import 'package:flutter/material.dart';
import '../models/nudge_models.dart';
import '../state/nudge_controller.dart';
import '../theme/nudge_theme.dart';
import '../widgets/nudge_cards.dart';
import '../widgets/quick_add_sheets.dart';
import '../widgets/settings_sheet.dart';

class TodayTab extends StatelessWidget {
  const TodayTab({
    super.key,
    required this.controller,
    required this.onJumpToTab,
  });

  final NudgeController controller;
  final ValueChanged<int> onJumpToTab;

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    final openTodos = controller.todos.where((t) => !t.isDone).take(4).toList();
    final upcomingReminders =
        controller.reminders.where((r) => !r.isCompleted).take(2).toList();
    final enabledAlarms =
        controller.alarms.where((a) => a.isEnabled).toList();

    AlarmItem? nextAlarm;
    if (enabledAlarms.isNotEmpty) {
      enabledAlarms.sort(
        (a, b) => a.nextOccurrence().compareTo(b.nextOccurrence()),
      );
      nextAlarm = enabledAlarms.first;
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      children: [
        // Stats Bento Strip
        Row(
          children: [
            _StatTile(
              label: 'OPEN TASKS',
              value: '${controller.openTodoCount}',
              accent: c.lime,
              onTap: () => onJumpToTab(1),
            ),
            const SizedBox(width: 10),
            _StatTile(
              label: 'NUDGES',
              value: '${controller.pendingReminderCount}',
              accent: c.butter,
              onTap: () => onJumpToTab(2),
            ),
            const SizedBox(width: 10),
            _StatTile(
              label: 'SNOOZES',
              value: '${controller.totalSnoozes}',
              accent: c.coral,
              darkTextOnAccent: false,
              onTap: () => onJumpToTab(3),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Next Alarm Card
        if (nextAlarm != null) ...[
          _SectionHeader(
            title: 'NEXT ALARM',
            actionLabel: 'Test Ring',
            onAction: controller.triggerDemoAlarm,
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => onJumpToTab(3),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.border, width: 1.5),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: c.coral,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.border, width: 1.2),
                    ),
                    child: const Icon(
                      Icons.alarm_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${nextAlarm.formattedTime12} ${nextAlarm.period}',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: c.ink,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          nextAlarm.label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: c.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.inkMuted),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
        ],

        // Priority To-Dos
        _SectionHeader(
          title: 'ON YOUR PLATE',
          actionLabel: '+ Add',
          onAction: () => showAddItemSheet(context, controller, initialTab: 0),
        ),
        const SizedBox(height: 8),
        if (openTodos.isEmpty)
          _EmptyCard(
            message: 'Nothing left! Go celebrate or invent new stress.',
            emoji: '✨',
          )
        else
          ...openTodos.map(
            (t) => TodoCard(
              item: t,
              onToggle: () => controller.toggleTodo(t.id),
              onDelete: () => controller.deleteTodo(t.id),
            ),
          ),

        const SizedBox(height: 14),
        _SectionHeader(
          title: 'COMING NUDGES',
          actionLabel: '+ Add',
          onAction: () => showAddItemSheet(context, controller, initialTab: 1),
        ),
        const SizedBox(height: 8),
        if (upcomingReminders.isEmpty)
          _EmptyCard(
            message: 'No pending reminders. Living purely on vibes.',
            emoji: '🫥',
          )
        else
          ...upcomingReminders.map(
            (r) => ReminderCard(
              item: r,
              onComplete: () => controller.completeReminder(r.id),
              onSnooze: () => controller.snoozeReminder(r.id),
              onDelete: () => controller.deleteReminder(r.id),
            ),
          ),
      ],
    );
  }
}

class TodosTab extends StatefulWidget {
  const TodosTab({super.key, required this.controller});
  final NudgeController controller;

  @override
  State<TodosTab> createState() => _TodosTabState();
}

class _TodosTabState extends State<TodosTab> {
  int _filter = 0; // 0: All, 1: Active, 2: Done

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    final items = widget.controller.todos.where((t) {
      if (_filter == 1) return !t.isDone;
      if (_filter == 2) return t.isDone;
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      children: [
        Row(
          children: [
            _filterPill(0, 'All', c),
            const SizedBox(width: 8),
            _filterPill(1, 'Active (${widget.controller.openTodoCount})', c),
            const SizedBox(width: 8),
            _filterPill(2, 'Done (${widget.controller.doneTodoCount})', c),
            const Spacer(),
            if (widget.controller.doneTodoCount > 0)
              TextButton(
                onPressed: widget.controller.clearCompletedTodos,
                child: Text(
                  'Sweep',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: c.coral,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          _EmptyCard(
            message: _filter == 2
                ? 'Zero finished tasks yet. No pressure (a little pressure).'
                : 'List is empty. Tap + or tell Nudge what to track.',
            emoji: '📝',
          )
        else
          ...items.map(
            (t) => TodoCard(
              item: t,
              onToggle: () => widget.controller.toggleTodo(t.id),
              onDelete: () => widget.controller.deleteTodo(t.id),
            ),
          ),
      ],
    );
  }

  Widget _filterPill(int idx, String label, NudgeColors c) {
    final selected = _filter == idx;
    return GestureDetector(
      onTap: () => setState(() => _filter = idx),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? c.ink : c.surface,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: c.border, width: 1.2),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: selected ? c.bg : c.ink,
          ),
        ),
      ),
    );
  }
}

class RemindersTab extends StatelessWidget {
  const RemindersTab({super.key, required this.controller});
  final NudgeController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    final items = controller.reminders;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: controller.sequentialRemindersEnabled ? c.lime : c.surfaceMuted,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.border, width: 1.3),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.repeat_rounded,
                size: 18,
                color: Color(0xFF151518),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  controller.sequentialRemindersEnabled
                      ? 'Sequential routine active • every ${controller.sequentialIntervalMinutes}m'
                      : 'Sequential interval routine is off',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: controller.sequentialRemindersEnabled
                        ? const Color(0xFF151518)
                        : c.ink,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => showSettingsSheet(context, controller),
                child: Text(
                  'Settings',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: controller.sequentialRemindersEnabled
                        ? const Color(0xFF151518)
                        : c.coral,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (controller.autoSuggestionsEnabled) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _quickPreset(
                context,
                '+ Drink Water (10m)',
                () => controller.addReminder(
                  'Drink a glass of water',
                  DateTime.now().add(const Duration(minutes: 10)),
                ),
                c,
              ),
              _quickPreset(
                context,
                '+ Eye Break (20m)',
                () => controller.addReminder(
                  'Look away from screen for 20s',
                  DateTime.now().add(const Duration(minutes: 20)),
                ),
                c,
              ),
              _quickPreset(
                context,
                '+ Test Nudge (5s)',
                () => controller.addReminder(
                  'Blink twice. This is your 5-second test nudge.',
                  DateTime.now().add(const Duration(seconds: 5)),
                ),
                c,
              ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        if (items.isEmpty)
          _EmptyCard(
            message: 'No reminders set. Boldly trusting your brain?',
            emoji: '🧠',
          )
        else
          ...items.map(
            (r) => ReminderCard(
              item: r,
              onComplete: () => controller.completeReminder(r.id),
              onSnooze: () => controller.snoozeReminder(r.id),
              onDelete: () => controller.deleteReminder(r.id),
            ),
          ),
      ],
    );
  }

  Widget _quickPreset(
    BuildContext context,
    String label,
    VoidCallback onTap,
    NudgeColors c,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.border, width: 1.2),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: c.ink,
          ),
        ),
      ),
    );
  }
}

class AlarmsTab extends StatelessWidget {
  const AlarmsTab({super.key, required this.controller});
  final NudgeController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    final alarms = controller.alarms;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      children: [
        GestureDetector(
          onTap: controller.triggerDemoAlarm,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: c.butter,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.border, width: 1.5),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.notifications_active_rounded,
                  color: Color(0xFF151518),
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Test Ringing Alarm Now (Preview Mascot Meltdown)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF151518),
                    ),
                  ),
                ),
                Icon(
                  Icons.play_arrow_rounded,
                  color: Color(0xFF151518),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (alarms.isEmpty)
          _EmptyCard(
            message: 'Zero alarms. Living life completely unscheduled.',
            emoji: '⏰',
          )
        else
          ...alarms.map(
            (a) => AlarmCard(
              alarm: a,
              onToggle: () => controller.toggleAlarm(a.id),
              onCycleRoast: () => controller.cycleAlarmRoast(a.id),
              onRingTest: () => controller.triggerAlarmNow(a),
              onDelete: () => controller.deleteAlarm(a.id),
            ),
          ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.accent,
    required this.onTap,
    this.darkTextOnAccent = true,
  });

  final String label;
  final String value;
  final Color accent;
  final VoidCallback onTap;
  final bool darkTextOnAccent;

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    final fg = darkTextOnAccent ? const Color(0xFF151518) : Colors.white;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: c.border, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: fg,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                  color: fg.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.0,
            color: c.inkMuted,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: onAction,
          child: Text(
            actionLabel,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: c.coral,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message, required this.emoji});

  final String message;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border, width: 1.5),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: c.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}
