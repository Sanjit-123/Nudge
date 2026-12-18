import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/nudge_models.dart';
import '../services/home_widget_service.dart';
import '../state/nudge_controller.dart';
import '../theme/nudge_theme.dart';
import 'mascot_widget.dart';
import 'quick_add_sheets.dart';

Future<void> showWidgetPreviewSheet(
  BuildContext context,
  NudgeController controller,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _WidgetPreviewSheet(controller: controller),
  );
}

class _WidgetPreviewSheet extends StatelessWidget {
  const _WidgetPreviewSheet({required this.controller});

  final NudgeController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    final isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final openTodos =
            controller.todos.where((t) => !t.isDone).take(2).toList();
        final enabledAlarms =
            controller.alarms.where((a) => a.isEnabled).toList()
              ..sort(
                (a, b) => a.nextOccurrence().compareTo(b.nextOccurrence()),
              );
        final nextAlarm = enabledAlarms.isNotEmpty
            ? '${enabledAlarms.first.formattedTime12} ${enabledAlarms.first.period}'
            : 'NO ALARM';

        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 32, 12, 12),
          child: Container(
            padding: const EdgeInsets.all(18),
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
                        child: const Text(
                          'ANDROID HOME WIDGETS',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.7,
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
                  const SizedBox(height: 4),
                  Text(
                    'Interactive preview — tap the blob or check a task right inside either widget.',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: c.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Simulated wallpaper frame
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: c.surfaceMuted,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: c.border, width: 1.2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sizeHeader('4×2 ASSISTANT WIDGET', isAndroid, () {
                          HomeWidgetService.requestPinWidget(wide: true);
                        }, c),
                        const SizedBox(height: 8),
                        _WideWidgetMock(
                          controller: controller,
                          nextAlarm: nextAlarm,
                          openTodos: openTodos,
                        ),
                        const SizedBox(height: 18),
                        _sizeHeader('2×2 COMPACT WIDGET', isAndroid, () {
                          HomeWidgetService.requestPinWidget(wide: false);
                        }, c),
                        const SizedBox(height: 8),
                        Center(
                          child: _CompactWidgetMock(
                            controller: controller,
                            nextAlarm: nextAlarm,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),
                  Text(
                    isAndroid
                        ? 'Tip: Long-press your Android home screen → Widgets → Nudge, or tap Pin above.'
                        : 'On an Android phone, long-press your home screen → Widgets → Nudge to pin either 2×2 or 4×2.',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: c.inkMuted,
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

  Widget _sizeHeader(
    String title,
    bool isAndroid,
    VoidCallback onPin,
    NudgeColors c,
  ) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
              color: c.inkMuted,
            ),
          ),
        ),
        if (isAndroid) ...[
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onPin,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: c.lime,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: c.border, width: 1),
              ),
              child: const Text(
                'PIN TO HOME',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF151518),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _CompactWidgetMock extends StatelessWidget {
  const _CompactWidgetMock({
    required this.controller,
    required this.nextAlarm,
  });

  final NudgeController controller;
  final String nextAlarm;

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    return Container(
      width: 184,
      height: 184,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: NudgeColors.light.bg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: NudgeColors.light.border, width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0x33000000), offset: Offset(0, 4), blurRadius: 8),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: c.butter,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: NudgeColors.light.border,
                        width: 1.2,
                      ),
                    ),
                    child: Text(
                      nextAlarm,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF151518),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: c.lime,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: NudgeColors.light.border,
                        width: 1.2,
                      ),
                    ),
                    child: Text(
                      '${controller.openTodoCount} TODO',
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF151518),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: controller.pokeMascot,
            child: BlobAvatar(mood: controller.mood, size: 64),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Center(
              child: Text(
                controller.speech,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                  color: Color(0xFF17171A),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WideWidgetMock extends StatelessWidget {
  const _WideWidgetMock({
    required this.controller,
    required this.nextAlarm,
    required this.openTodos,
  });

  final NudgeController controller;
  final String nextAlarm;
  final List<TodoItem> openTodos;

  @override
  Widget build(BuildContext context) {
    final c = context.nudgeColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: NudgeColors.light.bg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: NudgeColors.light.border, width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0x33000000), offset: Offset(0, 4), blurRadius: 8),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: controller.pokeMascot,
                  child: BlobAvatar(mood: controller.mood, size: 64),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: c.coral,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: NudgeColors.light.border,
                      width: 1.2,
                    ),
                  ),
                  child: Text(
                    '⏰ $nextAlarm',
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        controller.speech,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                          color: Color(0xFF17171A),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).pop();
                        showAddItemSheet(context, controller, initialTab: 0);
                      },
                      child: Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: c.lime,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: NudgeColors.light.border,
                            width: 1.2,
                          ),
                        ),
                        child: const Text(
                          '+',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF151518),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (openTodos.isEmpty)
                  _widgetTaskRow(
                    title: 'Zero tasks! Go touch grass.',
                    done: true,
                    onTap: null,
                    c: c,
                  )
                else
                  ...openTodos.map(
                    (t) => Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: _widgetTaskRow(
                        title: t.title,
                        done: t.isDone,
                        onTap: () => controller.toggleTodo(t.id),
                        c: c,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _widgetTaskRow({
    required String title,
    required bool done,
    required VoidCallback? onTap,
    required NudgeColors c,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: NudgeColors.light.border, width: 1.3),
        ),
        child: Row(
          children: [
            Container(
              width: 16,
              height: 16,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: done ? c.lime : Colors.white,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: NudgeColors.light.border, width: 1.3),
              ),
              child: done
                  ? const Icon(
                      Icons.check_rounded,
                      size: 12,
                      color: Color(0xFF151518),
                    )
                  : null,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF17171A),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
