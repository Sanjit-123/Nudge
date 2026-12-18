import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/nudge_models.dart';
import '../theme/nudge_theme.dart';

class TodoCard extends StatelessWidget {
  const TodoCard({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onDelete,
  });

  final TodoItem item;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    final priorityColor = switch (item.priority) {
      TodoPriority.high => c.coral,
      TodoPriority.normal => c.butter,
      TodoPriority.low => c.surfaceMuted,
    };

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: c.coral,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.border, width: 1.5),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: GestureDetector(
        onTap: onToggle,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: item.isDone ? c.surfaceMuted : c.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: c.border, width: 1.5),
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.elasticOut,
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: item.isDone ? c.lime : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: c.border, width: 1.8),
                ),
                child: item.isDone
                    ? const Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: Color(0xFF151518),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 180),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: item.isDone ? c.inkMuted : c.ink,
                    decoration: item.isDone
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                  child: Text(item.title),
                ),
              ),
              const SizedBox(width: 8),
              if (!item.isDone && item.priority == TodoPriority.high)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: priorityColor,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: c.border, width: 1),
                  ),
                  child: const Text(
                    'URGENT',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.item,
    required this.onComplete,
    required this.onSnooze,
    required this.onDelete,
  });

  final ReminderItem item;
  final VoidCallback onComplete;
  final VoidCallback onSnooze;
  final VoidCallback onDelete;

  String _relativeLabel(DateTime target) {
    final diff = target.difference(DateTime.now());
    if (diff.isNegative) {
      final mins = diff.inMinutes.abs();
      return mins < 1 ? 'Due right now' : 'Late by ${mins}m';
    }
    if (diff.inMinutes < 1) return 'In <1m';
    if (diff.inMinutes < 60) return 'In ${diff.inMinutes}m';
    if (diff.inHours < 24) return 'In ${diff.inHours}h ${diff.inMinutes % 60}m';
    return DateFormat('EEE, h:mm a').format(target);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    final overdue = item.isOverdue;

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: c.coral,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.border, width: 1.5),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: item.isCompleted ? c.surfaceMuted : c.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: overdue ? c.coral : c.border,
            width: overdue ? 2.0 : 1.5,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: item.isCompleted
                              ? c.lime
                              : (overdue ? c.coral : c.butter),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: c.border, width: 1),
                        ),
                        child: Text(
                          item.isCompleted
                              ? 'HANDLED'
                              : _relativeLabel(item.scheduledAt),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: overdue && !item.isCompleted
                                ? Colors.white
                                : const Color(0xFF151518),
                          ),
                        ),
                      ),
                      if (item.isSequential)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: c.surfaceMuted,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(color: c.border, width: 1),
                          ),
                          child: Text(
                            'SEQ ${item.sequenceStep ?? ''}/5 • ${item.intervalMinutes ?? 30}m',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: c.ink,
                            ),
                          ),
                        ),
                      if (item.snoozeCount > 0)
                        Text(
                          '• snoozed ${item.snoozeCount}x',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: c.inkMuted,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: item.isCompleted ? c.inkMuted : c.ink,
                      decoration: item.isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat('MMM d • h:mm a').format(item.scheduledAt),
                    style: TextStyle(
                      fontSize: 12,
                      color: c.inkMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (!item.isCompleted) ...[
              IconButton(
                tooltip: 'Snooze +10m',
                onPressed: onSnooze,
                icon: Icon(Icons.snooze_rounded, color: c.ink),
                style: IconButton.styleFrom(
                  backgroundColor: c.surfaceMuted,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: c.border, width: 1),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                tooltip: 'Done',
                onPressed: onComplete,
                icon: const Icon(
                  Icons.check_rounded,
                  color: Color(0xFF151518),
                ),
                style: IconButton.styleFrom(
                  backgroundColor: c.lime,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: c.border, width: 1),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AlarmCard extends StatelessWidget {
  const AlarmCard({
    super.key,
    required this.alarm,
    required this.onToggle,
    required this.onCycleRoast,
    required this.onRingTest,
    required this.onDelete,
  });

  final AlarmItem alarm;
  final VoidCallback onToggle;
  final VoidCallback onCycleRoast;
  final VoidCallback onRingTest;
  final VoidCallback onDelete;

  static const _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    final roastColor = switch (alarm.roastLevel) {
      RoastLevel.gentle => c.lime,
      RoastLevel.sarcastic => c.butter,
      RoastLevel.meltdown => c.coral,
    };

    return Dismissible(
      key: ValueKey(alarm.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: c.coral,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: c.border, width: 1.5),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: alarm.isEnabled ? c.surface : c.surfaceMuted,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: c.border, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  alarm.formattedTime12,
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.5,
                    color: alarm.isEnabled ? c.ink : c.inkMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    alarm.period,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: alarm.isEnabled ? c.ink : c.inkMuted,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Ring this alarm now',
                  onPressed: onRingTest,
                  icon: Icon(
                    Icons.notifications_active_outlined,
                    size: 20,
                    color: c.ink,
                  ),
                ),
                GestureDetector(
                  onTap: onToggle,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutBack,
                    width: 56,
                    height: 32,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: alarm.isEnabled ? c.lime : c.surfaceMuted,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: c.border, width: 1.5),
                    ),
                    child: AnimatedAlign(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutBack,
                      alignment: alarm.isEnabled
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: c.ink,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              alarm.label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: alarm.isEnabled ? c.ink : c.inkMuted,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (alarm.repeatDays.isEmpty)
                  Text(
                    'Once',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: c.inkMuted,
                    ),
                  )
                else
                  Row(
                    children: List.generate(7, (i) {
                      final active = alarm.repeatDays.contains(i + 1);
                      return Container(
                        width: 22,
                        height: 22,
                        margin: const EdgeInsets.only(right: 4),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active ? c.ink : Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: active ? c.ink : c.inkMuted.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          _dayLabels[i],
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: active ? c.bg : c.inkMuted,
                          ),
                        ),
                      );
                    }),
                  ),
                const Spacer(),
                GestureDetector(
                  onTap: onCycleRoast,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: roastColor,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: c.border, width: 1),
                    ),
                    child: Text(
                      'ROAST: ${alarm.roastLevel.name.toUpperCase()}',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: alarm.roastLevel == RoastLevel.meltdown
                            ? Colors.white
                            : const Color(0xFF151518),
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
  }
}
