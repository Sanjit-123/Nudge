import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_strings.dart';
import '../models/nudge_models.dart';
import 'nudge_humor.dart';

const _kTodosStorageKey = 'nudge_todos_v1';
const _kLanguageStorageKey = 'nudge_language_v1';
const _kCompactProvider = 'com.nudge.nudge_app.NudgeCompactWidgetProvider';
const _kWideProvider = 'com.nudge.nudge_app.NudgeWideWidgetProvider';

@pragma('vm:entry-point')
Future<void> nudgeWidgetBackgroundCallback(Uri? uri) async {
  if (uri == null) return;
  try {
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString(_kLanguageStorageKey) == 'ta'
        ? AppLanguage.ta
        : AppLanguage.en;
    final strings = AppStrings(lang);

    if (uri.host == 'poke') {
      final quip = NudgeHumor.onPoke(1, lang: lang);
      await HomeWidget.saveWidgetData<String>('mood', MascotMood.poked.name);
      await HomeWidget.saveWidgetData<String>(
        'mood_badge',
        strings.buddyBadge(MascotMood.poked),
      );
      await HomeWidget.saveWidgetData<String>('quip', quip);
      await HomeWidget.saveWidgetData<String>(
        'zero_tasks',
        strings.widgetZeroTasks,
      );
      await HomeWidgetService.refreshAndroidWidgets();
      return;
    }

    if (uri.host == 'toggle') {
      final id = uri.queryParameters['id'];
      if (id == null || id.isEmpty) return;

      final raw = prefs.getString(_kTodosStorageKey);
      if (raw == null) return;

      final list = (jsonDecode(raw) as List<dynamic>)
          .map((e) => TodoItem.fromJson(e as Map<String, dynamic>))
          .toList();

      final idx = list.indexWhere((t) => t.id == id);
      if (idx == -1) return;

      final current = list[idx];
      final nextDone = !current.isDone;
      list[idx] = current.copyWith(
        isDone: nextDone,
        completedAt: nextDone ? DateTime.now() : null,
        clearCompletedAt: !nextDone,
      );

      await prefs.setString(
        _kTodosStorageKey,
        encodeList(list, (t) => t.toJson()),
      );

      final openTodos = list.where((t) => !t.isDone).toList();
      final mood = nextDone ? MascotMood.celebrate : MascotMood.judging;
      final quip = nextDone
          ? NudgeHumor.onTodoCompleted(
              current.title,
              openTodos.length,
              lang: lang,
            )
          : NudgeHumor.onTodoUnchecked(lang: lang);

      await HomeWidgetService.writeWidgetSnapshot(
        mood: mood,
        quip: quip,
        openTodos: openTodos,
        lang: lang,
      );
      await HomeWidgetService.refreshAndroidWidgets();
    }
  } catch (_) {
    // Keep background widget handler resilient.
  }
}

class HomeWidgetService {
  HomeWidgetService._();

  @visibleForTesting
  static bool disableForTest = false;

  static bool get _isAndroid =>
      !disableForTest &&
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android;

  static Future<void> init({
    void Function(Uri? uri)? onWidgetLaunch,
  }) async {
    if (!_isAndroid) return;
    try {
      await HomeWidget.registerInteractivityCallback(
        nudgeWidgetBackgroundCallback,
      ).timeout(const Duration(seconds: 2));
      await HomeWidget.registerInteractivityCallback(
        nudgeWidgetBackgroundCallback,
        key: 'poke',
      ).timeout(const Duration(seconds: 2));
      await HomeWidget.registerInteractivityCallback(
        nudgeWidgetBackgroundCallback,
        key: 'todo1',
      ).timeout(const Duration(seconds: 2));
      await HomeWidget.registerInteractivityCallback(
        nudgeWidgetBackgroundCallback,
        key: 'todo2',
      ).timeout(const Duration(seconds: 2));

      final initialUri = await HomeWidget.initiallyLaunchedFromHomeWidget()
          .timeout(const Duration(seconds: 2));
      if (initialUri != null) {
        onWidgetLaunch?.call(initialUri);
      }
      HomeWidget.widgetClicked.listen((uri) {
        onWidgetLaunch?.call(uri);
      });
    } catch (_) {}
  }

  static Future<void> syncState({
    required MascotMood mood,
    required String speech,
    required List<TodoItem> todos,
    required List<AlarmItem> alarms,
    AppLanguage lang = AppLanguage.en,
  }) async {
    if (!_isAndroid) return;
    try {
      final strings = AppStrings(lang);
      final openTodos = todos.where((t) => !t.isDone).toList();
      final enabledAlarms = alarms.where((a) => a.isEnabled).toList()
        ..sort((a, b) => a.nextOccurrence().compareTo(b.nextOccurrence()));
      final nextAlarmText = enabledAlarms.isNotEmpty
          ? strings.formatTime(enabledAlarms.first)
          : strings.noAlarmText;

      await HomeWidget.saveWidgetData<String>('next_alarm', nextAlarmText);
      await writeWidgetSnapshot(
        mood: mood,
        quip: speech,
        openTodos: openTodos,
        lang: lang,
      );
      await refreshAndroidWidgets();
    } catch (_) {}
  }

  static Future<void> writeWidgetSnapshot({
    required MascotMood mood,
    required String quip,
    required List<TodoItem> openTodos,
    AppLanguage lang = AppLanguage.en,
  }) async {
    final strings = AppStrings(lang);
    await HomeWidget.saveWidgetData<String>('mood', mood.name);
    await HomeWidget.saveWidgetData<String>(
      'mood_badge',
      strings.buddyBadge(mood),
    );
    await HomeWidget.saveWidgetData<String>('quip', quip);
    await HomeWidget.saveWidgetData<int>('open_todos', openTodos.length);
    await HomeWidget.saveWidgetData<String>(
      'todo_badge',
      strings.widgetTodoBadge(openTodos.length),
    );
    await HomeWidget.saveWidgetData<String>(
      'zero_tasks',
      strings.widgetZeroTasks,
    );

    if (openTodos.isNotEmpty) {
      await HomeWidget.saveWidgetData<String>('todo1_id', openTodos[0].id);
      await HomeWidget.saveWidgetData<String>(
        'todo1_title',
        openTodos[0].title,
      );
      await HomeWidget.saveWidgetData<bool>(
        'todo1_done',
        openTodos[0].isDone,
      );
    } else {
      await HomeWidget.saveWidgetData<String>('todo1_id', '');
      await HomeWidget.saveWidgetData<String>('todo1_title', '');
      await HomeWidget.saveWidgetData<bool>('todo1_done', false);
    }

    if (openTodos.length > 1) {
      await HomeWidget.saveWidgetData<String>('todo2_id', openTodos[1].id);
      await HomeWidget.saveWidgetData<String>(
        'todo2_title',
        openTodos[1].title,
      );
      await HomeWidget.saveWidgetData<bool>(
        'todo2_done',
        openTodos[1].isDone,
      );
    } else {
      await HomeWidget.saveWidgetData<String>('todo2_id', '');
      await HomeWidget.saveWidgetData<String>('todo2_title', '');
      await HomeWidget.saveWidgetData<bool>('todo2_done', false);
    }
  }

  static Future<void> refreshAndroidWidgets() async {
    await HomeWidget.updateWidget(qualifiedAndroidName: _kCompactProvider);
    await HomeWidget.updateWidget(qualifiedAndroidName: _kWideProvider);
  }

  static Future<bool> isPinSupported() async {
    if (!_isAndroid) return false;
    try {
      return (await HomeWidget.isRequestPinWidgetSupported()) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> requestPinWidget({required bool wide}) async {
    if (!_isAndroid) return;
    try {
      await HomeWidget.requestPinWidget(
        qualifiedAndroidName: wide ? _kWideProvider : _kCompactProvider,
      );
    } catch (_) {}
  }
}
