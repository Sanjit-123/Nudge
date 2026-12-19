import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../l10n/app_strings.dart';
import '../models/nudge_models.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  AppLanguage language = AppLanguage.en;

  AppStrings get _s => AppStrings(language);

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    try {
      tz_data.initializeTimeZones();
    } catch (_) {
      // Fallback safely if timezone data fails in test environments.
    }

    try {
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const linuxSettings = LinuxInitializationSettings(
        defaultActionName: 'Open Nudge',
      );
      const windowsSettings = WindowsInitializationSettings(
        appName: 'Nudge',
        appUserModelId: 'com.nudge.NudgeApp',
        guid: 'd49b0314-ee7a-4626-bf79-97cdb8a991be',
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
        linux: linuxSettings,
        windows: windowsSettings,
      );

      await _plugin.initialize(settings: initSettings);

      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin =
            _plugin.resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        await androidPlugin?.requestNotificationsPermission();
        await androidPlugin?.requestExactAlarmsPermission();
      }
      _initialized = true;
    } catch (_) {
      // Never block app startup if OS notification bridge is unavailable.
      _initialized = false;
    }
  }

  int _stableId(String rawId) => rawId.hashCode & 0x7fffffff;

  NotificationDetails _details({required bool isAlarm}) {
    final ta = language == AppLanguage.ta;
    final channelId = isAlarm ? 'nudge_alarms_v2' : 'nudge_reminders_v2';
    final channelName = isAlarm
        ? (ta ? 'நட்ஜ் அலாரங்கள்' : 'Nudge Alarms')
        : (ta ? 'நட்ஜ் நினைவூட்டல்கள்' : 'Nudge Reminders');
    final channelDesc = isAlarm
        ? (ta ? 'நட்ஜ் எழுப்பும் அதிரடி அலாரம்' : 'Dramatic alarm wakeups from Nudge')
        : (ta ? 'நக்கல் & கியூட் நினைவூட்டல்கள்' : 'Gentle & sarcastic task nudges');

    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDesc,
        importance: Importance.max,
        priority: Priority.high,
        category: isAlarm
            ? AndroidNotificationCategory.alarm
            : AndroidNotificationCategory.reminder,
        fullScreenIntent: isAlarm,
        playSound: true,
        sound: RawResourceAndroidNotificationSound(
          isAlarm ? 'nudge_alarm' : 'nudge_chime',
        ),
        enableVibration: true,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        interruptionLevel: isAlarm
            ? InterruptionLevel.timeSensitive
            : InterruptionLevel.active,
      ),
      windows: const WindowsNotificationDetails(),
    );
  }

  Future<void> scheduleReminder(ReminderItem reminder) async {
    if (!_initialized || reminder.isCompleted) return;
    final now = DateTime.now();
    if (!reminder.scheduledAt.isAfter(now)) return;

    try {
      final tzDate = tz.TZDateTime.from(reminder.scheduledAt, tz.local);
      await _plugin.zonedSchedule(
        id: _stableId('rem_${reminder.id}'),
        title: _s.notificationReminderTitle,
        body: reminder.title,
        scheduledDate: tzDate,
        notificationDetails: _details(isAlarm: false),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'reminder:${reminder.id}',
      );
    } catch (_) {}
  }

  Future<void> cancelReminder(String id) async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: _stableId('rem_$id'));
    } catch (_) {}
  }

  Future<void> scheduleAlarm(AlarmItem alarm) async {
    if (!_initialized) return;
    final notifId = _stableId('alm_${alarm.id}');
    if (!alarm.isEnabled) {
      await cancelAlarm(alarm.id);
      return;
    }
    try {
      final next = alarm.nextOccurrence();
      final tzDate = tz.TZDateTime.from(next, tz.local);
      await _plugin.zonedSchedule(
        id: notifId,
        title: _s.notificationAlarmTitle(alarm),
        body: alarm.label,
        scheduledDate: tzDate,
        notificationDetails: _details(isAlarm: true),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: alarm.repeatDays.length == 7
            ? DateTimeComponents.time
            : null,
        payload: 'alarm:${alarm.id}',
      );
    } catch (_) {}
  }

  Future<void> cancelAlarm(String id) async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: _stableId('alm_$id'));
    } catch (_) {}
  }

  Future<void> showInstant({
    required String id,
    required String title,
    required String body,
    bool isAlarm = false,
  }) async {
    if (!_initialized) return;
    try {
      await _plugin.show(
        id: _stableId(id),
        title: title,
        body: body,
        notificationDetails: _details(isAlarm: isAlarm),
      );
    } catch (_) {}
  }
}
