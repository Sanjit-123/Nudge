import 'package:flutter/material.dart';
import '../services/command_parser.dart';
import '../state/nudge_controller.dart';
import '../theme/nudge_theme.dart';
import '../widgets/alarm_ring_overlay.dart';
import '../widgets/confetti_burst.dart';
import '../widgets/mascot_widget.dart';
import '../widgets/quick_add_sheets.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/widget_preview_sheet.dart';
import 'buddy_tab.dart';
import 'tabs.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final NudgeController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _tabIndex = 0;
  final _commandCtrl = TextEditingController();
  final _commandFocus = FocusNode();
  Offset _gazeTarget = Offset.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.controller.onRequestQuickAdd = () {
      if (mounted) {
        showAddItemSheet(context, widget.controller, initialTab: 0);
      }
    };
    _commandFocus.addListener(() {
      if (_commandFocus.hasFocus) {
        setState(() => _gazeTarget = const Offset(0, 0.85));
        widget.controller.onCommandTyping(_commandCtrl.text);
      } else {
        setState(() => _gazeTarget = Offset.zero);
        widget.controller.onCommandBlur(_commandCtrl.text.trim().isNotEmpty);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.controller.reloadFromStorage();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _commandCtrl.dispose();
    _commandFocus.dispose();
    super.dispose();
  }

  void _updateGaze(Offset localPos, Size boxSize) {
    if (boxSize.width <= 0 || boxSize.height <= 0) return;
    // Mascot sits roughly around (x=0.22*w, y=0.18*h)
    final anchorX = boxSize.width * 0.22;
    final anchorY = boxSize.height * 0.18;
    final dx = ((localPos.dx - anchorX) / (boxSize.width * 0.45)).clamp(-1.0, 1.0);
    final dy = ((localPos.dy - anchorY) / (boxSize.height * 0.45)).clamp(-1.0, 1.0);
    setState(() => _gazeTarget = Offset(dx, dy));
  }

  void _submitCommand() {
    final raw = _commandCtrl.text.trim();
    if (raw.isEmpty) return;
    final intent = widget.controller.handleSmartCommand(raw);
    _commandCtrl.clear();
    FocusScope.of(context).unfocus();

    setState(() {
      if (intent == ParsedIntentType.todo && _tabIndex == 2) _tabIndex = 1;
      if (intent == ParsedIntentType.reminder) _tabIndex = 2;
      if (intent == ParsedIntentType.alarm) _tabIndex = 3;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;

    return AnimatedBuilder(
      animation: ctrl,
      builder: (context, _) {
        final c = context.nudgeColors;
        final s = ctrl.strings;

        return Listener(
          onPointerHover: (e) {
            final size = MediaQuery.of(context).size;
            _updateGaze(e.position, size);
          },
          onPointerMove: (e) {
            final size = MediaQuery.of(context).size;
            _updateGaze(e.position, size);
          },
          child: Stack(
            children: [
              Scaffold(
              body: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      children: [
                        // Top minimal header
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: c.ink,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  s.brandPill,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.0,
                                    color: c.bg,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  s.pocketAssistant,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                    color: c.inkMuted,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: s.widgetsTooltip,
                                onPressed: () =>
                                    showWidgetPreviewSheet(context, ctrl),
                                icon: Icon(
                                  Icons.widgets_outlined,
                                  color: c.ink,
                                ),
                              ),
                              IconButton(
                                tooltip: s.settingsTooltip,
                                onPressed: () => showSettingsSheet(context, ctrl),
                                icon: Icon(
                                  Icons.tune_rounded,
                                  color: c.ink,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => showAddItemSheet(
                                  context,
                                  ctrl,
                                  initialTab:
                                      (_tabIndex == 0 || _tabIndex == 4)
                                          ? 0
                                          : _tabIndex - 1,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: c.lime,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: c.border,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.add_rounded,
                                    size: 20,
                                    color: Color(0xFF151518),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Interactive Mascot Stage (hidden on Buddy Playground tab)
                        if (_tabIndex != 4)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                            child: MascotStage(
                              mood: ctrl.mood,
                              speech: ctrl.speech,
                              strings: s,
                              onPoke: ctrl.pokeMascot,
                              onDoubleTap: ctrl.doubleTapMascot,
                              onTickle: ctrl.tickleMascot,
                              onSquishRelease: ctrl.squishReleaseMascot,
                              gazeTarget: _gazeTarget,
                              compact: _tabIndex != 0,
                            ),
                          ),

                        // Live Due Reminder Banner
                        if (ctrl.dueBannerReminder != null)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: c.coral,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: c.border, width: 1.5),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.notifications_active_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      ctrl.dueBannerReminder!.title,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => ctrl.snoozeReminder(
                                      ctrl.dueBannerReminder!.id,
                                    ),
                                    child: Text(
                                      s.plus10m,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => ctrl.completeReminder(
                                      ctrl.dueBannerReminder!.id,
                                    ),
                                    icon: const Icon(
                                      Icons.check_circle_rounded,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                        // Active Tab Content
                        Expanded(
                          child: IndexedStack(
                            index: _tabIndex,
                            children: [
                              TodayTab(
                                controller: ctrl,
                                onJumpToTab: (i) =>
                                    setState(() => _tabIndex = i),
                              ),
                              TodosTab(controller: ctrl),
                              RemindersTab(controller: ctrl),
                              AlarmsTab(controller: ctrl),
                              BuddyTab(
                                controller: ctrl,
                                gazeTarget: _gazeTarget,
                              ),
                            ],
                          ),
                        ),

                        // "Tell Nudge..." Smart Assistant Command Bar + Nav
                        Container(
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                          decoration: BoxDecoration(
                            color: c.surface,
                            border: Border(
                              top: BorderSide(color: c.border, width: 1.5),
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _commandCtrl,
                                      focusNode: _commandFocus,
                                      onChanged: ctrl.onCommandTyping,
                                      onSubmitted: (_) => _submitCommand(),
                                      style: TextStyle(
                                        fontSize: 13.5,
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
                                        hintText: s.commandHint(
                                          ctrl.autoSuggestionsEnabled,
                                        ),
                                        hintStyle: TextStyle(
                                          fontSize: 12.5,
                                          color: c.inkMuted,
                                        ),
                                        filled: true,
                                        fillColor: c.bg,
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          borderSide: BorderSide(
                                            color: c.border,
                                            width: 1.2,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          borderSide: BorderSide(
                                            color: c.border,
                                            width: 1.2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: _submitCommand,
                                    child: Container(
                                      padding: const EdgeInsets.all(11),
                                      decoration: BoxDecoration(
                                        color: c.ink,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Icon(
                                        Icons.arrow_upward_rounded,
                                        size: 18,
                                        color: c.bg,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: _navItem(
                                      0,
                                      Icons.home_rounded,
                                      s.navToday,
                                      c,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: _navItem(
                                      1,
                                      Icons.check_box_rounded,
                                      s.navTodo,
                                      c,
                                      badge: ctrl.openTodoCount,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: _navItem(
                                      2,
                                      Icons.bolt_rounded,
                                      s.navNudges,
                                      c,
                                      badge: ctrl.pendingReminderCount,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: _navItem(
                                      3,
                                      Icons.alarm_rounded,
                                      s.navAlarms,
                                      c,
                                      badge: ctrl.activeAlarmCount,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: _navItem(
                                      4,
                                      Icons.face_rounded,
                                      s.navBuddy,
                                      c,
                                      useBlobIcon: true,
                                    ),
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

            // Confetti Celebration Overlay
            Positioned.fill(
              child: ConfettiOverlay(burstTick: ctrl.confettiTick),
            ),

            // Full-Screen Alarm Takeover
            if (ctrl.ringingAlarm != null)
              Positioned.fill(
                child: AlarmRingOverlay(
                  alarm: ctrl.ringingAlarm!,
                  snoozeCount: ctrl.ringingSnoozeCount,
                  strings: s,
                  onSnoozeRoast: ctrl.snoozeRingingAlarm,
                  onSnoozeAndClose: () => ctrl.snoozeAndCloseAlarm(),
                  onDismiss: ctrl.dismissRingingAlarm,
                ),
              ),
          ],
        ),
        );
      },
    );
  }

  Widget _navItem(
    int idx,
    IconData icon,
    String label,
    NudgeColors c, {
    int badge = 0,
    bool useBlobIcon = false,
  }) {
    final selected = _tabIndex == idx;
    final fg = selected ? const Color(0xFF151518) : c.inkMuted;

    return GestureDetector(
      onTap: () => setState(() => _tabIndex = idx),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? c.butter : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: selected
              ? Border.all(color: c.border, width: 1.4)
              : Border.all(color: Colors.transparent, width: 1.4),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                if (useBlobIcon)
                  Container(
                    width: 24,
                    height: 22,
                    decoration: BoxDecoration(
                      color: fg,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(11),
                        bottom: Radius.circular(7),
                      ),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              color: selected ? c.butter : c.surface,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              color: selected ? c.butter : c.surface,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Icon(icon, size: 23, color: fg),
                if (badge > 0)
                  Positioned(
                    right: -9,
                    top: -5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFF151518)
                            : c.coral,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: selected ? c.butter : c.surface,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        '$badge',
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
