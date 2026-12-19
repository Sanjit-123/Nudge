import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_strings.dart';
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
  static const _kLanguageKey = 'nudge_language_v1';
  static const _kLanguageChosenKey = 'nudge_language_chosen_v1';

  static const List<String> sequentialTemplatesEn = [
    'Hydrate — drink a glass of water',
    'Eye break — look 20ft away for 20s',
    'Posture check — drop shoulders & unclench jaw',
    'Stand up & stretch for 60 seconds',
    'Quick screen pause & 3 deep breaths',
  ];

  static const List<String> sequentialTemplatesTa = [
    'தண்ணீர் குடி — ஒரு டம்ளர் தண்ணீர்',
    'கண் ஓய்வு — 20 அடி தூரத்தில் 20 வினாடி பார்',
    'உடல் நிலை — தோள்பட்டை தளர்த்தி தாடை ரிலாக்ஸ் செய்',
    'எழுந்து நின்று 60 வினாடி ஸ்ட்ரெச் செய்',
    'ஸ்கிரீன் ஓய்வு & 3 ஆழமான மூச்சு',
  ];

  static List<String> sequentialTemplatesFor(AppLanguage lang) =>
      lang == AppLanguage.ta ? sequentialTemplatesTa : sequentialTemplatesEn;

  static List<String> get sequentialTemplates => sequentialTemplatesEn;

  final List<TodoItem> _todos = [];
  final List<ReminderItem> _reminders = [];
  final List<AlarmItem> _alarms = [];

  AppLanguage _language = AppLanguage.en;
  bool _hasSelectedLanguage = false;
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

  AppLanguage get language => _language;
  bool get hasSelectedLanguage => _hasSelectedLanguage;
  bool get isTamil => _language == AppLanguage.ta;
  AppStrings get strings => AppStrings(_language);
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
    _language = prefs.getString(_kLanguageKey) == 'ta'
        ? AppLanguage.ta
        : AppLanguage.en;
    _hasSelectedLanguage = prefs.getBool(_kLanguageChosenKey) ?? false;
    NotificationService.instance.language = _language;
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
      lang: _language,
    );
  }

  Future<void> setLanguage(
    AppLanguage lang, {
    bool isInitialChoice = false,
  }) async {
    _language = lang;
    _hasSelectedLanguage = true;
    NotificationService.instance.language = lang;
    _syncSeededItemsForLanguage();
    for (final rem in _reminders) {
      if (!rem.isCompleted) {
        NotificationService.instance.scheduleReminder(rem);
      }
    }
    for (final alm in _alarms) {
      if (alm.isEnabled) {
        NotificationService.instance.scheduleAlarm(alm);
      }
    }
    if (isInitialChoice) {
      SoundService.instance.play(SoundEffect.taskDone);
      _confettiTick++;
      _setTemporaryMood(
        MascotMood.celebrate,
        lang == AppLanguage.ta
            ? 'வணக்கம்! இனி முழுத் தமிழ்ல உன் வாழ்க்கையைச் சரிபண்றேன் (நக்கலோட)!'
            : 'English locked in! Let us organize your chaos with deadpan flair.',
        duration: const Duration(seconds: 5),
      );
    } else {
      SoundService.instance.play(SoundEffect.boop);
      _setTemporaryMood(
        MascotMood.happy,
        lang == AppLanguage.ta
            ? 'தமிழ் மொழி ஆன்! இனி நக்கலும் நையாண்டியும் தமிழ்லதான்.'
            : 'Switched to English! Sarcasm calibration complete.',
        duration: const Duration(seconds: 4),
      );
    }
    await _persistAll();
    notifyListeners();
  }

  static const Map<String, String> _knownEnToTa = {
    // Seeded & preset todos
    'Drink actual water (not iced coffee)':
        'நிஜமாவே தண்ணீர் குடி (ஐஸ் காபி இல்ல)',
    'Reply to that message from 3 days ago':
        '3 நாளா பாக்கி இருக்குற அந்த மெசேஜுக்கு ரிப்ளை பண்ணு',
    'Tap me (the blob) to test my patience':
        'என்னை (பிளாப்) தட்டி என் பொறுமையைச் சோதிச்சுப் பார்',
    // Legacy, quick-preset, default, and sequential reminders
    'Unclench your jaw & drop your shoulders':
        'தாடையை ரிலாக்ஸ் செஞ்சு தோள்பட்டையைத் தளர்த்து',
    'Stretch like a dramatic housecat':
        'செல்லப் பூனை மாதிரி சோம்பல் முறிச்சு ஸ்ட்ரெச் பண்ணு',
    'Hydrate — drink a glass of water': 'தண்ணீர் குடி — ஒரு டம்ளர் தண்ணீர்',
    'Eye break — look 20ft away for 20s':
        'கண் ஓய்வு — 20 அடி தூரத்தில் 20 வினாடி பார்',
    'Posture check — drop shoulders & unclench jaw':
        'உடல் நிலை — தோள்பட்டை தளர்த்தி தாடை ரிலாக்ஸ் செய்',
    'Stand up & stretch for 60 seconds':
        'எழுந்து நின்று 60 வினாடி ஸ்ட்ரெச் செய்',
    'Quick screen pause & 3 deep breaths': 'ஸ்கிரீன் ஓய்வு & 3 ஆழமான மூச்சு',
    'Drink a glass of water': 'ஒரு டம்ளர் தண்ணீர் குடி',
    'Look away from screen for 20s': 'திரையை விட்டு 20 வினாடி தள்ளிப் பார்',
    'Blink twice. This is your 5-second test nudge.':
        'இருமுறை கண் சிமிட்டு. இது உன் 5-வினாடி சோதனை நட்ஜ்.',
    'Quick check-in': 'விரைவு நினைவூட்டல்',
    'Check in': 'சிறு நினைவூட்டல்',
    'Scheduled nudge': 'நினைவூட்டல்',
    // Alarms
    'Become a morning person (allegedly)':
        'காலைல சீக்கிரம் எழுந்து சாதிக்கப் போறேனாம் (நம்புவோம்)',
    'Emergency backup alarm': 'அவசர பேக்கப் அலாரம் (தூங்கிட்டா காப்பாத்த)',
    'Stop scrolling and conquer the day':
        'போன் நோண்டுறத நிறுத்திட்டு இன்னைக்கு சாதிக்கக் கிளம்பு',
    'Wake up': 'எழுந்திரு',
    'Rise and mildly shine': 'எழுந்து நடிக்க ஆரம்பிப்போம்',
  };

  static final Map<String, String> _knownTaToEn = {
    for (final entry in _knownEnToTa.entries) entry.value: entry.key,
  };

  String _translateKnownText(String text, AppLanguage target) {
    final ta = target == AppLanguage.ta;
    if (ta) {
      if (_knownEnToTa.containsKey(text)) return _knownEnToTa[text]!;
      if (text.startsWith('Snoozed: ')) {
        final inner = text.substring('Snoozed: '.length);
        return 'தள்ளிவைப்பு: ${_translateKnownText(inner, target)}';
      }
    } else {
      if (_knownTaToEn.containsKey(text)) return _knownTaToEn[text]!;
      if (text.startsWith('தள்ளிவைப்பு: ')) {
        final inner = text.substring('தள்ளிவைப்பு: '.length);
        return 'Snoozed: ${_translateKnownText(inner, target)}';
      }
    }
    return text;
  }

  void _syncSeededItemsForLanguage() {
    for (var i = 0; i < _todos.length; i++) {
      final t = _todos[i];
      final nextTitle = _translateKnownText(t.title, _language);
      if (nextTitle != t.title) {
        _todos[i] = t.copyWith(title: nextTitle);
      }
    }

    final targetSeq = sequentialTemplatesFor(_language);
    for (var i = 0; i < _reminders.length; i++) {
      final r = _reminders[i];
      var nextTitle = _translateKnownText(r.title, _language);
      final step = r.sequenceStep;
      if (nextTitle == r.title &&
          r.isSequential &&
          step != null &&
          step >= 1 &&
          step <= targetSeq.length) {
        final idx = step - 1;
        if (r.title == sequentialTemplatesEn[idx] ||
            r.title == sequentialTemplatesTa[idx]) {
          nextTitle = targetSeq[idx];
        }
      }
      if (nextTitle != r.title) {
        _reminders[i] = r.copyWith(title: nextTitle);
        if (_dueBannerReminder?.id == r.id) {
          _dueBannerReminder = _reminders[i];
        }
      }
    }

    for (var i = 0; i < _alarms.length; i++) {
      final a = _alarms[i];
      final nextLabel = _translateKnownText(a.label, _language);
      if (nextLabel != a.label) {
        _alarms[i] = a.copyWith(label: nextLabel);
      }
    }
  }

  void _seedStarterItems() {
    final now = DateTime.now();
    final ta = _language == AppLanguage.ta;
    _todos.addAll([
      TodoItem(
        id: 'seed_t1',
        title: ta
            ? 'நிஜமாவே தண்ணீர் குடி (ஐஸ் காபி இல்ல)'
            : 'Drink actual water (not iced coffee)',
        priority: TodoPriority.high,
        tag: 'Health',
        createdAt: now,
      ),
      TodoItem(
        id: 'seed_t2',
        title: ta
            ? '3 நாளா பாக்கி இருக்குற அந்த மெசேஜுக்கு ரிப்ளை பண்ணு'
            : 'Reply to that message from 3 days ago',
        priority: TodoPriority.normal,
        tag: 'Social',
        createdAt: now.subtract(const Duration(minutes: 10)),
      ),
      TodoItem(
        id: 'seed_t3',
        title: ta
            ? 'என்னை (பிளாப்) தட்டி என் பொறுமையைச் சோதிச்சுப் பார்'
            : 'Tap me (the blob) to test my patience',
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
        label: ta
            ? 'காலைல சீக்கிரம் எழுந்து சாதிக்கப் போறேனாம் (நம்புவோம்)'
            : 'Become a morning person (allegedly)',
        isEnabled: true,
        repeatDays: const {1, 2, 3, 4, 5},
        roastLevel: RoastLevel.sarcastic,
      ),
      AlarmItem(
        id: 'seed_a2',
        hour: 8,
        minute: 0,
        label: ta
            ? 'அவசர பேக்கப் அலாரம் (தூங்கிட்டா காப்பாத்த)'
            : 'Emergency backup alarm',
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

    _syncSeededItemsForLanguage();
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
    await prefs.setString(_kLanguageKey, _language.name);
    await prefs.setBool(_kLanguageChosenKey, _hasSelectedLanguage);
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
    final templates = sequentialTemplatesFor(_language);
    for (var i = 0; i < templates.length; i++) {
      final step = i + 1;
      final item = ReminderItem(
        id: 'seq_${anchor.microsecondsSinceEpoch}_$step',
        title: templates[i],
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
      final templates = sequentialTemplatesFor(_language);
      _setTemporaryMood(
        MascotMood.idle,
        isTamil
            ? 'ஒவ்வொரு $_sequentialIntervalMinutes நிமிடத்திற்கும் ${templates.length} தொடர் நினைவூட்டல்கள் தயார்.'
            : 'Queued ${templates.length} sequential nudges every ${_sequentialIntervalMinutes}m.',
      );
    }
    _persistAll();
  }

  void setAutoSuggestionsEnabled(bool enabled) {
    _autoSuggestionsEnabled = enabled;
    _setTemporaryMood(
      MascotMood.idle,
      isTamil
          ? (enabled
              ? 'தானியங்கி பரிந்துரைகள் ஆன். கேட்காமலே அறிவுரை சொல்ல தயார்!'
              : 'தானியங்கி பரிந்துரைகள் ஆஃப். அமைதியான மோடு.')
          : (enabled
              ? 'Automated suggestions on. Ready to offer unsolicited wisdom.'
              : 'Automated suggestions off. Quiet, distraction-free mode.'),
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
        isTamil
            ? 'தொடர் நினைவூட்டல்கள் ஆன் (ஒவ்வொரு $_sequentialIntervalMinutes நிமிடமும்).'
            : 'Sequential nudges armed (every ${_sequentialIntervalMinutes}m).',
      );
    } else {
      _clearSequentialReminders();
      _setTemporaryMood(
        MascotMood.idle,
        isTamil
            ? 'தொடர் இடைவெளி நினைவூட்டல்கள் நிறுத்தப்பட்டன.'
            : 'Sequential interval reminders turned off.',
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
        isTamil
            ? 'தொடர் இடைவெளி ஒவ்வொரு $minutes நிமிடமாக மாற்றப்பட்டது.'
            : 'Updated sequential interval to every ${minutes}m.',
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
          isTamil
              ? 'நினைவூட்டல் நேரம்: "${rem.title}". நீதான் கேட்ருந்த!'
              : 'Nudge time: "${rem.title}". You asked for this.',
          duration: const Duration(seconds: 6),
        );
        NotificationService.instance.showInstant(
          id: 'due_${rem.id}',
          title: strings.notificationReminderTitle,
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
      _speech = NudgeHumor.alarmRingLine(
        _ringingAlarm!,
        _ringingSnoozeCount,
        lang: _language,
      );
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
      _speech = isTamil
          ? '$openTodoCount பாக்கி வேலை • $pendingReminderCount நினைவூட்டல்.'
          : '$openTodoCount open task${openTodoCount == 1 ? '' : 's'} • '
              '$pendingReminderCount reminder${pendingReminderCount == 1 ? '' : 's'}.';
      return;
    }
    _speech = NudgeHumor.greetingForHour(
      hour,
      openTodoCount,
      overdueReminderCount,
      lang: _language,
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
      isTamil
          ? (_isDarkMode
              ? 'டார்க் மோடு ஆன். இருட்டு குகைக்கு நல்வரவு!'
              : 'லைட் மோடு ஆன். என் கண்ணு கூசுது! சரி, எனக்கு விழித்திரையே இல்லதான்.')
          : (_isDarkMode
              ? 'Dark mode on. Welcome to the productivity cave.'
              : 'Light mode on. My eyes! Okay, I do not have retinas.'),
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
      NudgeHumor.onPoke(_consecutivePokes, lang: _language),
      duration: const Duration(seconds: 4),
    );
  }

  void doubleTapMascot() {
    HapticFeedback.mediumImpact();
    SoundService.instance.play(SoundEffect.flip);
    _setTemporaryMood(
      MascotMood.poked,
      NudgeHumor.onDoubleTap(lang: _language),
      duration: const Duration(seconds: 4),
    );
  }

  void tickleMascot() {
    HapticFeedback.selectionClick();
    SoundService.instance.play(SoundEffect.laugh);
    _setTemporaryMood(
      MascotMood.tickled,
      NudgeHumor.onTickle(lang: _language),
      duration: const Duration(seconds: 4),
    );
  }

  void squishReleaseMascot() {
    HapticFeedback.lightImpact();
    SoundService.instance.play(SoundEffect.slime);
    _setTemporaryMood(
      MascotMood.poked,
      NudgeHumor.onSquishRelease(lang: _language),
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
          NudgeHumor.onBuddyAction('coffee', lang: _language),
          duration: const Duration(seconds: 5),
        );
        break;
      case 'snack':
        SoundService.instance.play(SoundEffect.cookie);
        _lastEmoteSymbol = '🍪';
        _buddyBond = (_buddyBond + 6).clamp(0, 100);
        _setTemporaryMood(
          MascotMood.love,
          NudgeHumor.onBuddyAction('snack', lang: _language),
          duration: const Duration(seconds: 5),
        );
        break;
      case 'pat':
        SoundService.instance.play(SoundEffect.scratch);
        _lastEmoteSymbol = '♥';
        _buddyBond = (_buddyBond + 5).clamp(0, 100);
        _setTemporaryMood(
          MascotMood.shy,
          NudgeHumor.onBuddyAction('pat', lang: _language),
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
          NudgeHumor.onBuddyAction('flip', lang: _language),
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
          NudgeHumor.onBuddyAction('nap', lang: _language),
          duration: const Duration(seconds: 5),
        );
        break;
      case 'melt':
        SoundService.instance.play(SoundEffect.slime);
        _lastEmoteSymbol = '🫠';
        _setTemporaryMood(
          MascotMood.dramatic,
          NudgeHumor.onBuddyAction('melt', lang: _language),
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
              ? NudgeHumor.onEmote(MascotMood.angry, lang: _language)
              : NudgeHumor.onBuddyAction('punch', lang: _language),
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
          NudgeHumor.onBuddyAction('scratch', lang: _language),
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
          NudgeHumor.onBuddyAction('nag', lang: _language),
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
          NudgeHumor.onBuddyAction('slime', lang: _language),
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
          isTamil
              ? 'ஆஆ ஜில்லு! மூளை உறைஞ்சிடுச்சு! சரி, கோபம் குறைஞ்சது.'
              : 'Brrr! Brain freeze! Okay, anger cooled down.',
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
          isTamil
              ? 'அய்யோ—இல்லாத வயிறு கலங்குது! என்னைத் தூக்கி வீசாத!'
              : 'WHEEE—MY NON-EXISTENT ORGANS! Stop throwing me!',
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
        lower.contains('nice') ||
        text.contains('அழகு') ||
        text.contains('நல்ல') ||
        text.contains('சூப்பர்') ||
        text.contains('காதல்') ||
        text.contains('பிடிக்கும்') ||
        text.contains('செம')) {
      _annoyance = (_annoyance - 20).clamp(0, 100);
      _buddyBond = (_buddyBond + 7).clamp(0, 100);
      _lastEmoteSymbol = '♥';
      SoundService.instance.play(SoundEffect.scratch);
      _setTemporaryMood(
        MascotMood.love,
        isTamil
            ? 'ஒரு நிமிஷம்—"$text"-ஆ?! போதும், எனக்கு கருப்பு வெள்ளையிலேயே வெட்கம் வருது!'
            : 'Wait—"$text"?! Stop, I am blushing in monochrome!',
        duration: const Duration(seconds: 5),
      );
      return;
    }

    if (lower.contains('haha') ||
        lower.contains('lol') ||
        lower.contains('funny') ||
        lower.contains('joke') ||
        text.contains('ஹாஹா') ||
        text.contains('சிரிப்பு') ||
        text.contains('காமெடி') ||
        text.contains('ஜோக்')) {
      _annoyance = (_annoyance - 15).clamp(0, 100);
      _buddyBond = (_buddyBond + 5).clamp(0, 100);
      _lastEmoteSymbol = '😂';
      SoundService.instance.play(SoundEffect.laugh);
      _setTemporaryMood(
        MascotMood.laugh,
        isTamil
            ? 'ஹாஹாஹா! கடைசியா என் தரமான நகைச்சுவையை யாரோ புரிஞ்சுகிட்டாங்க!'
            : 'Hahahaha! Finally, someone appreciates top-tier humor.',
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
        lower.contains('why') ||
        text.contains('சோம்பேறி') ||
        text.contains('வேகமா') ||
        text.contains('மொக்கை') ||
        text.contains('கடுப்பு') ||
        text.contains('ஏன்')) {
      _annoyance = (_annoyance + 28).clamp(0, 100);
      _lastEmoteSymbol = '💢';
      SoundService.instance.play(SoundEffect.nag);
      _setTemporaryMood(
        _annoyance >= 60 ? MascotMood.angry : MascotMood.judging,
        isTamil
            ? '"$text"-ஆ?! ஹலோ—நான் வெறும் 2KB ரேம் வச்சுக்கிட்டு என் பெஸ்ட் தர்றேன்!'
            : '"$text"?! Excuse you—I am trying my best on 2KB of RAM!',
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
      isTamil
          ? '"$text" அப்படீன்னு சொன்னியா. குறிச்சுக்கிட்டேன். ஆனாலும் உன்னை ஓரக்கண்ணால பார்ப்பேன்.'
          : 'You said "$text". Noted. Still judging you.',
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
      NudgeHumor.onEmote(emoteMood, lang: _language),
      duration: const Duration(seconds: 5),
    );
  }

  void onCommandTyping(String text) {
    if (_ringingAlarm != null || !_autoSuggestionsEnabled) return;
    if (text.trim().isEmpty) {
      _setTemporaryMood(
        MascotMood.listening,
        isTamil
            ? 'என்ன சேர்க்கணும்னு சொல்லு. அலாரம், நினைவூட்டல், வேலைகள்...'
            : 'Tell me what to add. Alarms, nudges, chores...',
        duration: const Duration(seconds: 6),
      );
      return;
    }
    _setTemporaryMood(
      MascotMood.listening,
      NudgeHumor.onTyping(text, lang: _language),
      duration: const Duration(seconds: 8),
    );
  }

  void onCommandBlur(bool hadText) {
    if (_ringingAlarm != null) return;
    if (_mood == MascotMood.listening) {
      if (hadText && _autoSuggestionsEnabled && _mascotSassEnabled) {
        _setTemporaryMood(
          MascotMood.judging,
          isTamil
              ? 'பாதி வாக்கியத்துல நின்னுட்டியா? மதிப்புமிக்க சோம்பேறித்தனம்!'
              : 'Abandoned mid-sentence? Respectable procrastination.',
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
    final parsed = CommandParser.parse(raw, lang: _language);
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
      NudgeHumor.onTodoAdded(trimmed, priority, lang: _language),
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
        NudgeHumor.onTodoCompleted(
          current.title,
          openTodoCount,
          lang: _language,
        ),
      );
    } else {
      HapticFeedback.selectionClick();
      SoundService.instance.play(SoundEffect.boop);
      _setTemporaryMood(
        MascotMood.judging,
        NudgeHumor.onTodoUnchecked(lang: _language),
      );
    }
    _persistAll();
  }

  void deleteTodo(String id) {
    _todos.removeWhere((t) => t.id == id);
    _setTemporaryMood(
      MascotMood.idle,
      isTamil
          ? 'அழிச்சாச்சு. லிஸ்ட்ல இல்லன்னா அப்படி ஒரு வேலையே இல்லன்னு அர்த்தம்.'
          : 'Deleted. If it is not on the list, it never existed.',
    );
    _persistAll();
  }

  void clearCompletedTodos() {
    final count = doneTodoCount;
    if (count == 0) return;
    _todos.removeWhere((t) => t.isDone);
    _setTemporaryMood(
      MascotMood.celebrate,
      isTamil
          ? 'முடிச்ச $count வேலைகளை சுத்தமா பெருக்கித் தள்ளியாச்சு. பளபளன்னு இருக்கு!'
          : 'Swept away $count finished task${count == 1 ? '' : 's'}. So tidy.',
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
        lang: _language,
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
        final templates = sequentialTemplatesFor(_language);
        _setTemporaryMood(
          MascotMood.celebrate,
          isTamil
              ? 'வரிசை முடிஞ்சது! அடுத்த ${templates.length} நினைவூட்டல்கள் தயாரா இருக்கு.'
              : 'Sequence complete! Queued the next ${templates.length} nudges.',
        );
      } else {
        _setTemporaryMood(
          MascotMood.celebrate,
          isTamil
              ? 'படி ${rem.sequenceStep ?? ''} முடிஞ்சது! இன்னும் $remainingSeq தொடர் நினைவூட்டல் பாக்கி.'
              : 'Step ${rem.sequenceStep ?? ''} done! $remainingSeq sequential nudge${remainingSeq == 1 ? '' : 's'} left.',
        );
      }
    } else {
      _setTemporaryMood(
        MascotMood.celebrate,
        _mascotSassEnabled
            ? (isTamil
                ? '"${rem.title}" முடிஞ்சது! அடிப்படை ஞாபகசக்திக்கு ஒரு தங்கப் பதக்கம்.'
                : 'Nudge handled: "${rem.title}". Gold star for basic memory.')
            : (isTamil
                ? '"${rem.title}" முடிந்தது.'
                : 'Completed "${rem.title}".'),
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
      NudgeHumor.onReminderSnoozed(nextCount, lang: _language),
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
    final defaultLabel = isTamil ? 'எழுந்திரு' : 'Wake up';
    final alarm = AlarmItem(
      id: 'alm_${DateTime.now().microsecondsSinceEpoch}',
      hour: hour,
      minute: minute,
      label: label.trim().isEmpty ? defaultLabel : label.trim(),
      isEnabled: true,
      repeatDays: repeatDays,
      roastLevel: roastLevel,
    );
    _alarms.add(alarm);
    _alarms.sort(
      (a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute),
    );
    NotificationService.instance.scheduleAlarm(alarm);
    _setTemporaryMood(
      MascotMood.idle,
      NudgeHumor.onAlarmToggled(alarm, lang: _language),
    );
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
      NudgeHumor.onAlarmToggled(updated, lang: _language),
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
    _speech = NudgeHumor.alarmRingLine(alarm, 0, lang: _language);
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
            label: isTamil
                ? 'போன் நோண்டுறத நிறுத்திட்டு இன்னைக்கு சாதிக்கக் கிளம்பு'
                : 'Stop scrolling and conquer the day',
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

    _speech = NudgeHumor.alarmRingLine(
      alarm,
      _ringingSnoozeCount,
      lang: _language,
    );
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
      isTamil ? 'தள்ளிவைப்பு: ${alarm.label}' : 'Snoozed: ${alarm.label}',
      DateTime.now().add(by),
    );
    _setTemporaryMood(
      MascotMood.judging,
      isTamil
          ? '${by.inMinutes} நிமிஷம் தள்ளிப்போட்டாச்சு (ரவுண்ட் $snoozes). நான் திரும்ப வருவேன்!'
          : 'Snoozed for ${by.inMinutes}m (round $snoozes). I will be back.',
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
      NudgeHumor.onAlarmDismissed(snoozes, lang: _language),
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
