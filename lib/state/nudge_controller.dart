import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/nudge_models.dart';
import '../services/command_parser.dart';
import '../services/home_widget_service.dart';
import '../services/notification_service.dart';
import '../services/nudge_humor.dart';
import '../services/sound_service.dart';

class NudgeController extends ChangeNotifier {
  static const _kTodosKey = 'nudge_todos_v1';
  static const _kRemindersKey = 'nudge_reminders_v1';
  static const _kAlarmsKey = 'nudge_alarms_v1';
  static const _kDarkModeKey = 'nudge_dark_mode_v1';
  static const _kSnoozesKey = 'nudge_total_snoozes_v1';
  static const _kSeededKey = 'nudge_seeded_v1';
  static const _kAutoSuggestionsKey = 'nudge_auto_suggestions_v1';
  static const _kSequentialEnabledKey = 'nudge_seq_reminders_v1';
  static const _kSequentialIntervalKey = 'nudge_seq_interval_v1';
  static const _kMascotSassKey = 'nudge_mascot_sass_v1';
  static const _kSoundEnabledKey = 'nudge_sound_enabled_v1';

  static const List<String> sequentialTemplates = [
    'Hydrate — drink a glass of water',
    'Eye break — look 20ft away for 20s',
    'Posture check — drop shoulders & unclench jaw',
    'Stand up & stretch for 60 seconds',
    'Quick screen pause & 3 deep breaths',
  ];

  final List<TodoItem> _todos = [];
  final List<ReminderItem> _reminders = [];
  final List<AlarmItem> _alarms = [];

  bool _isDarkMode = false;
  bool _autoSuggestionsEnabled = true;
  bool _sequentialRemindersEnabled = true;
  int _sequentialIntervalMinutes = 30;
  bool _mascotSassEnabled = true;
  bool _soundEnabled = true;
  bool _isLoaded = false;
  int _totalSnoozes = 0;
  int _consecutivePokes = 0;
  int _confettiTick = 0;
  int _buddyBond = 65;
  int _annoyance = 10;
  int _buddyEmoteTick = 0;
  int _buddyFlipTick = 0;
  int _buddyPunchTick = 0;
  String _lastEmoteSymbol = '✨';

  MascotMood _mood = MascotMood.idle;
  String _speech = 'Loading your questionable life choices...';

  AlarmItem? _ringingAlarm;
  int _ringingSnoozeCount = 0;
  ReminderItem? _dueBannerReminder;

  Timer? _clockTimer;
  Timer? _moodResetTimer;
  Timer? _pokeResetTimer;
  String? _lastTriggeredAlarmMinuteKey;

  List<TodoItem> get todos => List.unmodifiable(_todos);
  List<ReminderItem> get reminders => List.unmodifiable(_reminders);
  List<AlarmItem> get alarms => List.unmodifiable(_alarms);

  bool get isDarkMode => _isDarkMode;
  bool get autoSuggestionsEnabled => _autoSuggestionsEnabled;
  bool get sequentialRemindersEnabled => _sequentialRemindersEnabled;
  int get sequentialIntervalMinutes => _sequentialIntervalMinutes;
  bool get mascotSassEnabled => _mascotSassEnabled;
  bool get soundEnabled => _soundEnabled;
  bool get isLoaded => _isLoaded;
  int get totalSnoozes => _totalSnoozes;
  int get confettiTick => _confettiTick;
  int get buddyBond => _buddyBond;
  int get annoyance => _annoyance;
  int get buddyEmoteTick => _buddyEmoteTick;
  int get buddyFlipTick => _buddyFlipTick;
  int get buddyPunchTick => _buddyPunchTick;
  String get lastEmoteSymbol => _lastEmoteSymbol;
  MascotMood get mood => _mood;
  String get speech => _speech;
  AlarmItem? get ringingAlarm => _ringingAlarm;
  int get ringingSnoozeCount => _ringingSnoozeCount;
  ReminderItem? get dueBannerReminder => _dueBannerReminder;

  int get openTodoCount => _todos.where((t) => !t.isDone).length;
  int get doneTodoCount => _todos.where((t) => t.isDone).length;
  int get activeAlarmCount => _alarms.where((a) => a.isEnabled).length;
  int get pendingReminderCount =>
      _reminders.where((r) => !r.isCompleted).length;
  int get overdueReminderCount =>
      _reminders.where((r) => r.isOverdue).length;

  VoidCallback? onRequestQuickAdd;

  Future<void> init() async {
    await NotificationService.instance.init();
    await HomeWidgetService.init(
      onWidgetLaunch: (uri) {
        reloadFromStorage();
        if (uri?.host == 'add') {
          onRequestQuickAdd?.call();
        }
      },
    );
    final prefs = await SharedPreferences.getInstance();

    _isDarkMode = prefs.getBool(_kDarkModeKey) ?? false;
    _autoSuggestionsEnabled = prefs.getBool(_kAutoSuggestionsKey) ?? true;
    _sequentialRemindersEnabled =
        prefs.getBool(_kSequentialEnabledKey) ?? true;
    _sequentialIntervalMinutes = prefs.getInt(_kSequentialIntervalKey) ?? 30;
    _mascotSassEnabled = prefs.getBool(_kMascotSassKey) ?? true;
    _soundEnabled = prefs.getBool(_kSoundEnabledKey) ?? true;
    SoundService.instance.enabled = _soundEnabled;
    _totalSnoozes = prefs.getInt(_kSnoozesKey) ?? 0;

    final seeded = prefs.getBool(_kSeededKey) ?? false;
    if (!seeded) {
      _seedStarterItems();
      await prefs.setBool(_kSeededKey, true);
      await _persistAll(prefs);
    } else {
      _loadFromPrefs(prefs);
    }

    _isLoaded = true;
    _refreshBaselineMood();
    _syncAndroidWidget();
    _startTicker();
    notifyListeners();
  }

  Future<void> reloadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    _loadFromPrefs(prefs);
    _refreshBaselineMood();
    notifyListeners();
  }

  void _syncAndroidWidget() {
    HomeWidgetService.syncState(
      mood: _mood,
      speech: _speech,
      todos: _todos,
      alarms: _alarms,
    );
  }

  void _seedStarterItems() {
    final now = DateTime.now();
    _todos.addAll([
      TodoItem(
        id: 'seed_t1',
        title: 'Drink actual water (not iced coffee)',
        priority: TodoPriority.high,
        tag: 'Health',
        createdAt: now,
      ),
      TodoItem(
        id: 'seed_t2',
        title: 'Reply to that message from 3 days ago',
        priority: TodoPriority.normal,
        tag: 'Social',
        createdAt: now.subtract(const Duration(minutes: 10)),
      ),
      TodoItem(
        id: 'seed_t3',
        title: 'Tap me (the blob) to test my patience',
        priority: TodoPriority.low,
        tag: 'Fun',
        createdAt: now.subtract(const Duration(minutes: 20)),
      ),
    ]);

    _scheduleSequentialRemindersIntoList(now);

    _alarms.addAll([
      AlarmItem(
        id: 'seed_a1',
        hour: 7,
        minute: 15,
        label: 'Become a morning person (allegedly)',
        isEnabled: true,
        repeatDays: const {1, 2, 3, 4, 5},
        roastLevel: RoastLevel.sarcastic,
      ),
      AlarmItem(
        id: 'seed_a2',
        hour: 8,
        minute: 0,
        label: 'Emergency backup alarm',
        isEnabled: false,
        repeatDays: const {1, 2, 3, 4, 5},
        roastLevel: RoastLevel.meltdown,
      ),
    ]);
  }

  void _loadFromPrefs(SharedPreferences prefs) {
    final todosRaw = prefs.getString(_kTodosKey);
    if (todosRaw != null) {
      final list = jsonDecode(todosRaw) as List<dynamic>;
      _todos
        ..clear()
        ..addAll(list.map((e) => TodoItem.fromJson(e as Map<String, dynamic>)));
    }

    final remindersRaw = prefs.getString(_kRemindersKey);
    if (remindersRaw != null) {
      final list = jsonDecode(remindersRaw) as List<dynamic>;
      _reminders
        ..clear()
        ..addAll(
          list.map((e) => ReminderItem.fromJson(e as Map<String, dynamic>)),
        );
    }

    final alarmsRaw = prefs.getString(_kAlarmsKey);
    if (alarmsRaw != null) {
      final list = jsonDecode(alarmsRaw) as List<dynamic>;
      _alarms
        ..clear()
        ..addAll(
          list.map((e) => AlarmItem.fromJson(e as Map<String, dynamic>)),
        );
    }
  }

  Future<void> _persistAll([SharedPreferences? existing]) async {
    final prefs = existing ?? await SharedPreferences.getInstance();
    await prefs.setString(_kTodosKey, encodeList(_todos, (t) => t.toJson()));
    await prefs.setString(
      _kRemindersKey,
      encodeList(_reminders, (r) => r.toJson()),
    );
    await prefs.setString(
      _kAlarmsKey,
      encodeList(_alarms, (a) => a.toJson()),
    );
    await prefs.setBool(_kDarkModeKey, _isDarkMode);
    await prefs.setBool(_kAutoSuggestionsKey, _autoSuggestionsEnabled);
    await prefs.setBool(
      _kSequentialEnabledKey,
      _sequentialRemindersEnabled,
    );
    await prefs.setInt(_kSequentialIntervalKey, _sequentialIntervalMinutes);
    await prefs.setBool(_kMascotSassKey, _mascotSassEnabled);
    await prefs.setBool(_kSoundEnabledKey, _soundEnabled);
    await prefs.setInt(_kSnoozesKey, _totalSnoozes);
    _syncAndroidWidget();
  }

  void _scheduleSequentialRemindersIntoList(DateTime anchor) {
    final interval = _sequentialIntervalMinutes;
    for (var i = 0; i < sequentialTemplates.length; i++) {
      final step = i + 1;
      final item = ReminderItem(
        id: 'seq_${anchor.microsecondsSinceEpoch}_$step',
        title: sequentialTemplates[i],
        scheduledAt: anchor.add(Duration(minutes: interval * step)),
        isSequential: true,
        sequenceStep: step,
        intervalMinutes: interval,
      );
      _reminders.add(item);
      NotificationService.instance.scheduleReminder(item);
    }
    _reminders.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
  }

  void _clearSequentialReminders() {
    for (final rem in _reminders.where((r) => r.isSequential)) {
      NotificationService.instance.cancelReminder(rem.id);
      if (_dueBannerReminder?.id == rem.id) {
        _dueBannerReminder = null;
      }
    }
    _reminders.removeWhere((r) => r.isSequential);
  }

  void resetSequentialReminders() {
    _clearSequentialReminders();
    if (_sequentialRemindersEnabled) {
      _scheduleSequentialRemindersIntoList(DateTime.now());
      _setTemporaryMood(
        MascotMood.idle,
        'Queued ${sequentialTemplates.length} sequential nudges every ${_sequentialIntervalMinutes}m.',
      );
    }
    _persistAll();
  }

  void setAutoSuggestionsEnabled(bool enabled) {
    _autoSuggestionsEnabled = enabled;
    _setTemporaryMood(
      MascotMood.idle,
      enabled
          ? 'Automated suggestions on. Ready to offer unsolicited wisdom.'
          : 'Automated suggestions off. Quiet, distraction-free mode.',
    );
    _persistAll();
  }

  void setSequentialRemindersEnabled(bool enabled) {
    _sequentialRemindersEnabled = enabled;
    if (enabled) {
      _clearSequentialReminders();
      _scheduleSequentialRemindersIntoList(DateTime.now());
      _setTemporaryMood(
        MascotMood.idle,
        'Sequential nudges armed (every ${_sequentialIntervalMinutes}m).',
      );
    } else {
      _clearSequentialReminders();
      _setTemporaryMood(
        MascotMood.idle,
        'Sequential interval reminders turned off.',
      );
    }
    _persistAll();
  }

  void setSequentialIntervalMinutes(int minutes) {
    _sequentialIntervalMinutes = minutes;
    if (_sequentialRemindersEnabled) {
      _clearSequentialReminders();
      _scheduleSequentialRemindersIntoList(DateTime.now());
      _setTemporaryMood(
        MascotMood.idle,
        'Updated sequential interval to every ${minutes}m.',
      );
    } else {
      notifyListeners();
    }
    _persistAll();
  }

  void setMascotSassEnabled(bool enabled) {
    _mascotSassEnabled = enabled;
    _refreshBaselineMood();
    _persistAll();
    notifyListeners();
  }

  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
    SoundService.instance.enabled = enabled;
    if (!enabled) {
      SoundService.instance.stopAlarmLoop();
    } else {
      SoundService.instance.play(SoundEffect.boop);
    }
    _persistAll();
    notifyListeners();
  }

  void _startTicker() {
    _clockTimer?.cancel();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _checkScheduleTick();
    });
  }

  void _checkScheduleTick() {
    final now = DateTime.now();

    // 1) Check alarms on minute boundary (first 3 seconds window for resilience)
    if (_ringingAlarm == null && now.second < 3) {
      final minuteKey =
          '${now.year}-${now.month}-${now.day}-${now.hour}:${now.minute}';
      if (_lastTriggeredAlarmMinuteKey != minuteKey) {
        for (final alarm in _alarms) {
          if (!alarm.isEnabled) continue;
          final dayMatches =
              alarm.repeatDays.isEmpty || alarm.repeatDays.contains(now.weekday);
          if (dayMatches &&
              alarm.hour == now.hour &&
              alarm.minute == now.minute) {
            _lastTriggeredAlarmMinuteKey = minuteKey;
            triggerAlarmNow(alarm);
            break;
          }
        }
      }
    }

    // 2) Check newly due reminders
    var changed = false;
    for (var i = 0; i < _reminders.length; i++) {
      final rem = _reminders[i];
      if (!rem.isCompleted && !rem.notified && !now.isBefore(rem.scheduledAt)) {
        _reminders[i] = rem.copyWith(notified: true);
        _dueBannerReminder = _reminders[i];
        _setTemporaryMood(
          MascotMood.judging,
          'Nudge time: "${rem.title}". You asked for this.',
          duration: const Duration(seconds: 6),
        );
        NotificationService.instance.showInstant(
          id: 'due_${rem.id}',
          title: 'Nudge Reminder',
          body: rem.title,
        );
        SoundService.instance.play(SoundEffect.reminder);
        HapticFeedback.mediumImpact();
        changed = true;
      }
    }
    if (changed) {
      _persistAll();
      notifyListeners();
    }
  }

  void _refreshBaselineMood() {
    final hour = DateTime.now().hour;
    if (_ringingAlarm != null) {
      _mood = MascotMood.alarm;
      _speech = NudgeHumor.alarmRingLine(_ringingAlarm!, _ringingSnoozeCount);
      return;
    }
    if (overdueReminderCount > 0 && _mascotSassEnabled) {
      _mood = MascotMood.judging;
    } else if (hour >= 23 || hour < 5) {
      _mood = MascotMood.sleeping;
    } else {
      _mood = MascotMood.idle;
    }
    if (!_autoSuggestionsEnabled || !_mascotSassEnabled) {
      _speech =
          '$openTodoCount open task${openTodoCount == 1 ? '' : 's'} • '
          '$pendingReminderCount reminder${pendingReminderCount == 1 ? '' : 's'}.';
      return;
    }
    _speech = NudgeHumor.greetingForHour(
      hour,
      openTodoCount,
      overdueReminderCount,
    );
  }

  void _setTemporaryMood(
    MascotMood tempMood,
    String line, {
    Duration duration = const Duration(seconds: 4),
  }) {
    _moodResetTimer?.cancel();
    _mood = tempMood;
    _speech = line;
    notifyListeners();

    _moodResetTimer = Timer(duration, () {
      if (_ringingAlarm == null) {
        _refreshBaselineMood();
        notifyListeners();
      }
    });
  }

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    _setTemporaryMood(
      MascotMood.idle,
      _isDarkMode
          ? 'Dark mode on. Welcome to the productivity cave.'
          : 'Light mode on. My eyes! Okay, I do not have retinas.',
      duration: const Duration(seconds: 3),
    );
    _persistAll();
  }

  void pokeMascot() {
    HapticFeedback.lightImpact();
    SoundService.instance.play(SoundEffect.boop);
    _consecutivePokes++;
    _pokeResetTimer?.cancel();
    _pokeResetTimer = Timer(const Duration(seconds: 5), () {
      _consecutivePokes = 0;
    });

    final mood = _consecutivePokes >= 3
        ? MascotMood.dramatic
        : _consecutivePokes == 2
            ? MascotMood.judging
            : MascotMood.poked;
    _setTemporaryMood(
      mood,
      NudgeHumor.onPoke(_consecutivePokes),
      duration: const Duration(seconds: 4),
    );
  }

  void doubleTapMascot() {
    HapticFeedback.mediumImpact();
    SoundService.instance.play(SoundEffect.flip);
    _setTemporaryMood(
      MascotMood.poked,
      NudgeHumor.onDoubleTap(),
      duration: const Duration(seconds: 4),
    );
  }

  void tickleMascot() {
    HapticFeedback.selectionClick();
    SoundService.instance.play(SoundEffect.laugh);
    _setTemporaryMood(
      MascotMood.tickled,
      NudgeHumor.onTickle(),
      duration: const Duration(seconds: 4),
    );
  }

  void squishReleaseMascot() {
    HapticFeedback.lightImpact();
    SoundService.instance.play(SoundEffect.slime);
    _setTemporaryMood(
      MascotMood.poked,
      NudgeHumor.onSquishRelease(),
      duration: const Duration(seconds: 3),
    );
  }

  void performBuddyAction(String action) {
    HapticFeedback.mediumImpact();
    _buddyEmoteTick++;
    switch (action) {
      case 'coffee':
        SoundService.instance.play(SoundEffect.coffee);
        _lastEmoteSymbol = '☕';
        _buddyBond = (_buddyBond + 4).clamp(0, 100);
        _setTemporaryMood(
          MascotMood.hyper,
          NudgeHumor.onBuddyAction('coffee'),
          duration: const Duration(seconds: 5),
        );
        break;
      case 'snack':
        SoundService.instance.play(SoundEffect.cookie);
        _lastEmoteSymbol = '🍪';
        _buddyBond = (_buddyBond + 6).clamp(0, 100);
        _setTemporaryMood(
          MascotMood.love,
          NudgeHumor.onBuddyAction('snack'),
          duration: const Duration(seconds: 5),
        );
        break;
      case 'pat':
        SoundService.instance.play(SoundEffect.scratch);
        _lastEmoteSymbol = '♥';
        _buddyBond = (_buddyBond + 5).clamp(0, 100);
        _setTemporaryMood(
          MascotMood.shy,
          NudgeHumor.onBuddyAction('pat'),
          duration: const Duration(seconds: 5),
        );
        break;
      case 'tickle':
        _lastEmoteSymbol = '🤭';
        _buddyBond = (_buddyBond + 3).clamp(0, 100);
        tickleMascot();
        break;
      case 'flip':
        SoundService.instance.play(SoundEffect.flip);
        _lastEmoteSymbol = '✨';
        _buddyFlipTick++;
        _confettiTick++;
        _buddyBond = (_buddyBond + 4).clamp(0, 100);
        _setTemporaryMood(
          MascotMood.celebrate,
          NudgeHumor.onBuddyAction('flip'),
          duration: const Duration(seconds: 4),
        );
        break;
      case 'boop':
        _lastEmoteSymbol = '👆';
        pokeMascot();
        break;
      case 'nap':
        SoundService.instance.play(SoundEffect.snooze);
        _lastEmoteSymbol = '💤';
        _setTemporaryMood(
          MascotMood.sleeping,
          NudgeHumor.onBuddyAction('nap'),
          duration: const Duration(seconds: 5),
        );
        break;
      case 'melt':
        SoundService.instance.play(SoundEffect.slime);
        _lastEmoteSymbol = '🫠';
        _setTemporaryMood(
          MascotMood.dramatic,
          NudgeHumor.onBuddyAction('melt'),
          duration: const Duration(seconds: 5),
        );
        break;
      case 'punch':
        HapticFeedback.heavyImpact();
        SoundService.instance.play(SoundEffect.punch);
        _buddyPunchTick++;
        _annoyance = (_annoyance + 25).clamp(0, 100);
        _buddyBond = (_buddyBond - 4).clamp(0, 100);
        _lastEmoteSymbol = _annoyance >= 70 ? '💢' : '💥';
        final nextMood = _annoyance >= 70 ? MascotMood.angry : MascotMood.dizzy;
        _setTemporaryMood(
          nextMood,
          _annoyance >= 70
              ? NudgeHumor.onEmote(MascotMood.angry)
              : NudgeHumor.onBuddyAction('punch'),
          duration: const Duration(seconds: 5),
        );
        break;
      case 'scratch':
        HapticFeedback.selectionClick();
        SoundService.instance.play(SoundEffect.scratch);
        _annoyance = (_annoyance - 15).clamp(0, 100);
        _buddyBond = (_buddyBond + 5).clamp(0, 100);
        _lastEmoteSymbol = '🐾';
        _setTemporaryMood(
          MascotMood.happy,
          NudgeHumor.onBuddyAction('scratch'),
          duration: const Duration(seconds: 5),
        );
        break;
      case 'nag':
        HapticFeedback.mediumImpact();
        SoundService.instance.play(SoundEffect.nag);
        _annoyance = (_annoyance + 20).clamp(0, 100);
        _lastEmoteSymbol = '💢';
        _setTemporaryMood(
          _annoyance >= 60 ? MascotMood.angry : MascotMood.judging,
          NudgeHumor.onBuddyAction('nag'),
          duration: const Duration(seconds: 5),
        );
        break;
      case 'slime':
        SoundService.instance.play(SoundEffect.slime);
        _annoyance = (_annoyance - 8).clamp(0, 100);
        _buddyBond = (_buddyBond + 3).clamp(0, 100);
        _lastEmoteSymbol = '🫧';
        _setTemporaryMood(
          MascotMood.happy,
          NudgeHumor.onBuddyAction('slime'),
          duration: const Duration(seconds: 4),
        );
        break;
      case 'ice':
        HapticFeedback.lightImpact();
        SoundService.instance.play(SoundEffect.ice);
        _annoyance = (_annoyance - 40).clamp(0, 100);
        _buddyBond = (_buddyBond + 2).clamp(0, 100);
        _lastEmoteSymbol = '🧊';
        _setTemporaryMood(
          MascotMood.shy,
          'Brrr! Brain freeze! Okay, anger cooled down.',
          duration: const Duration(seconds: 4),
        );
        break;
      case 'fling':
        HapticFeedback.mediumImpact();
        SoundService.instance.play(SoundEffect.flip);
        _annoyance = (_annoyance + 10).clamp(0, 100);
        _lastEmoteSymbol = '💫';
        _setTemporaryMood(
          MascotMood.dizzy,
          'WHEEE—MY NON-EXISTENT ORGANS! Stop throwing me!',
          duration: const Duration(seconds: 4),
        );
        break;
    }
  }

  void onUserSayToBuddy(String message) {
    final text = message.trim();
    if (text.isEmpty) return;
    final lower = text.toLowerCase();
    _buddyEmoteTick++;

    if (lower.contains('love') ||
        lower.contains('cute') ||
        lower.contains('good') ||
        lower.contains('best') ||
        lower.contains('nice')) {
      _annoyance = (_annoyance - 20).clamp(0, 100);
      _buddyBond = (_buddyBond + 7).clamp(0, 100);
      _lastEmoteSymbol = '♥';
      SoundService.instance.play(SoundEffect.scratch);
      _setTemporaryMood(
        MascotMood.love,
        'Wait—"$text"?! Stop, I am blushing in monochrome!',
        duration: const Duration(seconds: 5),
      );
      return;
    }

    if (lower.contains('haha') ||
        lower.contains('lol') ||
        lower.contains('funny') ||
        lower.contains('joke')) {
      _annoyance = (_annoyance - 15).clamp(0, 100);
      _buddyBond = (_buddyBond + 5).clamp(0, 100);
      _lastEmoteSymbol = '😂';
      SoundService.instance.play(SoundEffect.laugh);
      _setTemporaryMood(
        MascotMood.laugh,
        'Hahahaha! Finally, someone appreciates top-tier humor.',
        duration: const Duration(seconds: 5),
      );
      return;
    }

    if (lower.contains('lazy') ||
        lower.contains('hurry') ||
        lower.contains('stupid') ||
        lower.contains('annoying') ||
        lower.contains('hate') ||
        lower.contains('ugh') ||
        lower.contains('why')) {
      _annoyance = (_annoyance + 28).clamp(0, 100);
      _lastEmoteSymbol = '💢';
      SoundService.instance.play(SoundEffect.nag);
      _setTemporaryMood(
        _annoyance >= 60 ? MascotMood.angry : MascotMood.judging,
        '"$text"?! Excuse you—I am trying my best on 2KB of RAM!',
        duration: const Duration(seconds: 5),
      );
      return;
    }

    // Default playful nag reply
    _annoyance = (_annoyance + 14).clamp(0, 100);
    _lastEmoteSymbol = '💬';
    SoundService.instance.play(SoundEffect.boop);
    _setTemporaryMood(
      _annoyance >= 65 ? MascotMood.angry : MascotMood.judging,
      'You said "$text". Noted. Still judging you.',
      duration: const Duration(seconds: 5),
    );
  }

  void triggerEmote(MascotMood emoteMood, String symbol) {
    HapticFeedback.selectionClick();
    _lastEmoteSymbol = symbol;
    _buddyEmoteTick++;
    if (emoteMood == MascotMood.angry) {
      _annoyance = (_annoyance + 25).clamp(0, 100);
      SoundService.instance.play(SoundEffect.nag);
    } else if (emoteMood == MascotMood.happy ||
        emoteMood == MascotMood.laugh ||
        emoteMood == MascotMood.love) {
      _annoyance = (_annoyance - 20).clamp(0, 100);
      _buddyBond = (_buddyBond + 3).clamp(0, 100);
      SoundService.instance.play(
        emoteMood == MascotMood.laugh ? SoundEffect.laugh : SoundEffect.scratch,
      );
    } else if (emoteMood == MascotMood.dizzy) {
      SoundService.instance.play(SoundEffect.punch);
    } else if (emoteMood == MascotMood.hyper) {
      SoundService.instance.play(SoundEffect.coffee);
    } else if (emoteMood == MascotMood.celebrate) {
      SoundService.instance.play(SoundEffect.taskDone);
    } else {
      SoundService.instance.play(SoundEffect.boop);
    }
    _setTemporaryMood(
      emoteMood,
      NudgeHumor.onEmote(emoteMood),
      duration: const Duration(seconds: 5),
    );
  }

  void onCommandTyping(String text) {
    if (_ringingAlarm != null || !_autoSuggestionsEnabled) return;
    if (text.trim().isEmpty) {
      _setTemporaryMood(
        MascotMood.listening,
        'Tell me what to add. Alarms, nudges, chores...',
        duration: const Duration(seconds: 6),
      );
      return;
    }
    _setTemporaryMood(
      MascotMood.listening,
      NudgeHumor.onTyping(text),
      duration: const Duration(seconds: 8),
    );
  }

  void onCommandBlur(bool hadText) {
    if (_ringingAlarm != null) return;
    if (_mood == MascotMood.listening) {
      if (hadText && _autoSuggestionsEnabled && _mascotSassEnabled) {
        _setTemporaryMood(
          MascotMood.judging,
          'Abandoned mid-sentence? Respectable procrastination.',
          duration: const Duration(seconds: 3),
        );
      } else {
        _refreshBaselineMood();
        notifyListeners();
      }
    }
  }

  /// Processes a natural-language command from the "Tell Nudge..." bar.
  ParsedIntentType handleSmartCommand(String raw) {
    final parsed = CommandParser.parse(raw);
    if (parsed.title.isEmpty) return ParsedIntentType.todo;

    switch (parsed.type) {
      case ParsedIntentType.todo:
        addTodo(parsed.title, priority: parsed.priority);
        break;
      case ParsedIntentType.reminder:
        addReminder(
          parsed.title,
          parsed.scheduledAt ?? DateTime.now().add(const Duration(minutes: 15)),
        );
        break;
      case ParsedIntentType.alarm:
        addAlarm(
          hour: parsed.hour ?? 7,
          minute: parsed.minute ?? 30,
          label: parsed.title,
        );
        break;
    }
    return parsed.type;
  }

  // --- Todos ---

  void addTodo(
    String title, {
    TodoPriority priority = TodoPriority.normal,
    String tag = 'General',
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;

    final item = TodoItem(
      id: 'todo_${DateTime.now().microsecondsSinceEpoch}',
      title: trimmed,
      priority: priority,
      tag: tag,
      createdAt: DateTime.now(),
    );
    _todos.insert(0, item);
    _setTemporaryMood(
      MascotMood.idle,
      NudgeHumor.onTodoAdded(trimmed, priority),
    );
    _persistAll();
  }

  void toggleTodo(String id) {
    final idx = _todos.indexWhere((t) => t.id == id);
    if (idx == -1) return;

    final current = _todos[idx];
    final nextDone = !current.isDone;
    _todos[idx] = current.copyWith(
      isDone: nextDone,
      completedAt: nextDone ? DateTime.now() : null,
      clearCompletedAt: !nextDone,
    );

    if (nextDone) {
      HapticFeedback.mediumImpact();
      SoundService.instance.play(SoundEffect.taskDone);
      _confettiTick++;
      _setTemporaryMood(
        MascotMood.celebrate,
        NudgeHumor.onTodoCompleted(current.title, openTodoCount),
      );
    } else {
      HapticFeedback.selectionClick();
      SoundService.instance.play(SoundEffect.boop);
      _setTemporaryMood(MascotMood.judging, NudgeHumor.onTodoUnchecked());
    }
    _persistAll();
  }

  void deleteTodo(String id) {
    _todos.removeWhere((t) => t.id == id);
    _setTemporaryMood(
      MascotMood.idle,
      'Deleted. If it is not on the list, it never existed.',
    );
    _persistAll();
  }

  void clearCompletedTodos() {
    final count = doneTodoCount;
    if (count == 0) return;
    _todos.removeWhere((t) => t.isDone);
    _setTemporaryMood(
      MascotMood.celebrate,
      'Swept away $count finished task${count == 1 ? '' : 's'}. So tidy.',
    );
    _persistAll();
  }

  // --- Reminders ---

  void addReminder(String title, DateTime scheduledAt) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;

    final item = ReminderItem(
      id: 'rem_${DateTime.now().microsecondsSinceEpoch}',
      title: trimmed,
      scheduledAt: scheduledAt,
    );
    _reminders.add(item);
    _reminders.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    NotificationService.instance.scheduleReminder(item);
    _setTemporaryMood(
      MascotMood.idle,
      NudgeHumor.onReminderAdded(
        trimmed,
        scheduledAt.difference(DateTime.now()),
      ),
    );
    _persistAll();
  }

  void completeReminder(String id) {
    final idx = _reminders.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    final rem = _reminders[idx];
    _reminders[idx] = rem.copyWith(isCompleted: true);
    if (_dueBannerReminder?.id == id) {
      _dueBannerReminder = null;
    }
    NotificationService.instance.cancelReminder(id);
    HapticFeedback.mediumImpact();
    SoundService.instance.play(SoundEffect.taskDone);
    _confettiTick++;

    if (rem.isSequential && _sequentialRemindersEnabled) {
      final remainingSeq = _reminders
          .where((r) => r.isSequential && !r.isCompleted)
          .length;
      if (remainingSeq == 0) {
        _clearSequentialReminders();
        _scheduleSequentialRemindersIntoList(DateTime.now());
        _setTemporaryMood(
          MascotMood.celebrate,
          'Sequence complete! Queued the next ${sequentialTemplates.length} nudges.',
        );
      } else {
        _setTemporaryMood(
          MascotMood.celebrate,
          'Step ${rem.sequenceStep ?? ''} done! $remainingSeq sequential nudge${remainingSeq == 1 ? '' : 's'} left.',
        );
      }
    } else {
      _setTemporaryMood(
        MascotMood.celebrate,
        _mascotSassEnabled
            ? 'Nudge handled: "${rem.title}". Gold star for basic memory.'
            : 'Completed "${rem.title}".',
      );
    }
    _persistAll();
  }

  void snoozeReminder(String id, {Duration by = const Duration(minutes: 10)}) {
    final idx = _reminders.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    final rem = _reminders[idx];
    final nextCount = rem.snoozeCount + 1;
    final updated = rem.copyWith(
      scheduledAt: DateTime.now().add(by),
      snoozeCount: nextCount,
      notified: false,
      isCompleted: false,
    );
    _reminders[idx] = updated;
    _reminders.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    if (_dueBannerReminder?.id == id) {
      _dueBannerReminder = null;
    }
    _totalSnoozes++;

    NotificationService.instance.scheduleReminder(updated);
    HapticFeedback.selectionClick();
    SoundService.instance.play(SoundEffect.snooze);
    _setTemporaryMood(
      nextCount >= 3 ? MascotMood.dramatic : MascotMood.judging,
      NudgeHumor.onReminderSnoozed(nextCount),
    );
    _persistAll();
  }

  void deleteReminder(String id) {
    _reminders.removeWhere((r) => r.id == id);
    if (_dueBannerReminder?.id == id) {
      _dueBannerReminder = null;
    }
    NotificationService.instance.cancelReminder(id);
    _persistAll();
    notifyListeners();
  }

  void dismissDueBanner() {
    _dueBannerReminder = null;
    notifyListeners();
  }

  // --- Alarms ---

  void addAlarm({
    required int hour,
    required int minute,
    required String label,
    Set<int> repeatDays = const <int>{},
    RoastLevel roastLevel = RoastLevel.sarcastic,
  }) {
    final alarm = AlarmItem(
      id: 'alm_${DateTime.now().microsecondsSinceEpoch}',
      hour: hour,
      minute: minute,
      label: label.trim().isEmpty ? 'Wake up' : label.trim(),
      isEnabled: true,
      repeatDays: repeatDays,
      roastLevel: roastLevel,
    );
    _alarms.add(alarm);
    _alarms.sort(
      (a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute),
    );
    NotificationService.instance.scheduleAlarm(alarm);
    _setTemporaryMood(MascotMood.idle, NudgeHumor.onAlarmToggled(alarm));
    _persistAll();
  }

  void toggleAlarm(String id) {
    final idx = _alarms.indexWhere((a) => a.id == id);
    if (idx == -1) return;
    final updated = _alarms[idx].copyWith(isEnabled: !_alarms[idx].isEnabled);
    _alarms[idx] = updated;
    NotificationService.instance.scheduleAlarm(updated);
    HapticFeedback.selectionClick();
    _setTemporaryMood(
      updated.isEnabled ? MascotMood.idle : MascotMood.judging,
      NudgeHumor.onAlarmToggled(updated),
    );
    _persistAll();
  }

  void cycleAlarmRoast(String id) {
    final idx = _alarms.indexWhere((a) => a.id == id);
    if (idx == -1) return;
    final current = _alarms[idx];
    final nextLevel = RoastLevel
        .values[(current.roastLevel.index + 1) % RoastLevel.values.length];
    _alarms[idx] = current.copyWith(roastLevel: nextLevel);
    HapticFeedback.selectionClick();
    _persistAll();
    notifyListeners();
  }

  void deleteAlarm(String id) {
    _alarms.removeWhere((a) => a.id == id);
    NotificationService.instance.cancelAlarm(id);
    _persistAll();
    notifyListeners();
  }

  void triggerAlarmNow(AlarmItem alarm) {
    _moodResetTimer?.cancel();
    _ringingAlarm = alarm;
    _ringingSnoozeCount = 0;
    _mood = MascotMood.alarm;
    _speech = NudgeHumor.alarmRingLine(alarm, 0);
    HapticFeedback.heavyImpact();
    SoundService.instance.startAlarmLoop(alarm.roastLevel);
    notifyListeners();
  }

  void triggerDemoAlarm() {
    final target = _alarms.isNotEmpty
        ? _alarms.first
        : AlarmItem(
            id: 'demo_alarm',
            hour: DateTime.now().hour,
            minute: DateTime.now().minute,
            label: 'Stop scrolling and conquer the day',
            roastLevel: RoastLevel.meltdown,
          );
    triggerAlarmNow(target);
  }

  void snoozeRingingAlarm() {
    final alarm = _ringingAlarm;
    if (alarm == null) return;
    _ringingSnoozeCount++;
    _totalSnoozes++;
    HapticFeedback.mediumImpact();
    SoundService.instance.play(SoundEffect.snooze);

    if (kDebugMode) {
      // Keep UI instant & reactive.
    }
    // In-app demo/real snooze: dismiss overlay and schedule a reminder nudge in 5 mins
    // (or stay dramatic if user wants to see the roast right away!).
    _speech = NudgeHumor.alarmRingLine(alarm, _ringingSnoozeCount);
    notifyListeners();
  }

  void snoozeAndCloseAlarm({Duration by = const Duration(minutes: 5)}) {
    final alarm = _ringingAlarm;
    if (alarm == null) return;
    final snoozes = _ringingSnoozeCount + 1;
    _totalSnoozes++;
    _ringingAlarm = null;
    _ringingSnoozeCount = 0;
    SoundService.instance.stopAlarmLoop();
    SoundService.instance.play(SoundEffect.snooze);

    addReminder(
      'Snoozed: ${alarm.label}',
      DateTime.now().add(by),
    );
    _setTemporaryMood(
      MascotMood.judging,
      'Snoozed for ${by.inMinutes}m (round $snoozes). I will be back.',
    );
    _persistAll();
  }

  void dismissRingingAlarm() {
    final alarm = _ringingAlarm;
    if (alarm == null) return;
    final snoozes = _ringingSnoozeCount;
    _ringingAlarm = null;
    _ringingSnoozeCount = 0;

    // One-time alarms auto-disable after firing.
    if (alarm.repeatDays.isEmpty) {
      final idx = _alarms.indexWhere((a) => a.id == alarm.id);
      if (idx != -1) {
        _alarms[idx] = _alarms[idx].copyWith(isEnabled: false);
      }
    }

    HapticFeedback.heavyImpact();
    SoundService.instance.stopAlarmLoop();
    SoundService.instance.play(SoundEffect.taskDone);
    _confettiTick++;
    _setTemporaryMood(
      MascotMood.celebrate,
      NudgeHumor.onAlarmDismissed(snoozes),
      duration: const Duration(seconds: 5),
    );
    _persistAll();
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _moodResetTimer?.cancel();
    _pokeResetTimer?.cancel();
    super.dispose();
  }
}
