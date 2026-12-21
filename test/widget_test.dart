import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nudge_app/main.dart';
import 'package:nudge_app/models/nudge_models.dart';
import 'package:nudge_app/screens/slime_playground_page.dart';
import 'package:nudge_app/services/command_parser.dart';
import 'package:nudge_app/services/home_widget_service.dart';
import 'package:nudge_app/services/sound_service.dart';
import 'package:nudge_app/state/nudge_controller.dart';
import 'package:nudge_app/widgets/slime_sandbox.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('CommandParser detects alarms, reminders, and high-priority todos in English and Tamil', () {
    final alarm = CommandParser.parse('alarm 7:30 am wake up');
    expect(alarm.type, ParsedIntentType.alarm);
    expect(alarm.hour, 7);
    expect(alarm.minute, 30);
    expect(alarm.title, 'Wake up');

    final reminder = CommandParser.parse('remind me in 15 mins stretch');
    expect(reminder.type, ParsedIntentType.reminder);
    expect(reminder.title, 'Stretch');
    expect(reminder.scheduledAt, isNotNull);

    final todo = CommandParser.parse('Buy oat milk !high');
    expect(todo.type, ParsedIntentType.todo);
    expect(todo.title, 'Buy oat milk');
    expect(todo.priority, TodoPriority.high);

    final taAlarm = CommandParser.parse(
      'அலாரம் 6:45 காலை எழுப்பு',
      lang: AppLanguage.ta,
    );
    expect(taAlarm.type, ParsedIntentType.alarm);
    expect(taAlarm.hour, 6);
    expect(taAlarm.minute, 45);

    final taReminder = CommandParser.parse(
      '15 நிமிடத்தில் நினைவூட்டு தண்ணீர் குடி',
      lang: AppLanguage.ta,
    );
    expect(taReminder.type, ParsedIntentType.reminder);
    expect(taReminder.scheduledAt, isNotNull);

    final taTodo = CommandParser.parse(
      'பால் வாங்கு !அவசரம்',
      lang: AppLanguage.ta,
    );
    expect(taTodo.type, ParsedIntentType.todo);
    expect(taTodo.priority, TodoPriority.high);
  });

  test('SoundService synthesizes valid PCM WAV audio for alarms, chimes, and toys', () {
    for (final effect in [
      SoundEffect.alarmMeltdown,
      SoundEffect.reminder,
      SoundEffect.punch,
      SoundEffect.slime,
      SoundEffect.laugh,
    ]) {
      final wav = SoundService.instance.synthesizeBytes(effect);
      expect(wav.length, greaterThan(44));
      expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(wav.sublist(8, 12)), 'WAVE');
    }
  });

  testWidgets('NudgeApp asks language first and switches cleanly between English and Tamil', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    HomeWidgetService.disableForTest = true;
    SoundService.disableForTest = true;
    SharedPreferences.setMockInitialValues({});
    final controller = NudgeController();
    await controller.init();

    await tester.pumpWidget(NudgeApp(controller: controller));
    await tester.pump();

    // Opening splash animation plays first on startup
    expect(find.byKey(const ValueKey('opening_splash_overlay')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byKey(const ValueKey('opening_splash_overlay')), findsOneWidget);

    // After ~1.8s it fades out cleanly and reveals the Language Picker
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump();
    expect(find.byKey(const ValueKey('opening_splash_overlay')), findsNothing);

    // First-launch Language Picker shown next
    expect(find.byKey(const ValueKey('lang_pick_ta')), findsOneWidget);
    expect(find.byKey(const ValueKey('lang_pick_en')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('lang_pick_en')));
    await tester.pump();

    expect(find.text('NUDGE.'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('To-Do'), findsOneWidget);
    expect(find.text('Nudges'), findsOneWidget);
    expect(find.text('Alarms'), findsOneWidget);

    // Poke mascot (wait past double-tap disambiguation window)
    await tester.tap(find.text('TAP ME'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(controller.mood, MascotMood.poked);

    // Tickle mascot
    controller.tickleMascot();
    await tester.pump();
    expect(controller.mood, MascotMood.tickled);

    // Live typing reaction
    controller.onCommandTyping('alarm 6:30am');
    await tester.pump();
    expect(controller.mood, MascotMood.listening);

    // Sequential basic reminders seeded cleanly
    expect(controller.reminders.where((r) => r.isSequential).length, 5);

    // Open Settings and disable Automated Suggestions
    await tester.tap(find.byTooltip('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('SETTINGS'), findsOneWidget);
    expect(find.text('Sound Effects'), findsOneWidget);
    expect(find.text('Automated Suggestions'), findsOneWidget);
    expect(find.text('Sequential Interval Reminders'), findsOneWidget);

    await tester.tap(find.text('Automated Suggestions'));
    await tester.pump();
    expect(controller.autoSuggestionsEnabled, isFalse);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Add task, reminder, or alarm...'), findsOneWidget);

    // Open Android Home Widgets preview sheet
    await tester.tap(find.byTooltip('Android Home Widgets'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('ANDROID HOME WIDGETS'), findsOneWidget);
    expect(find.text('4×2 ASSISTANT WIDGET'), findsOneWidget);
    expect(find.text('2×2 COMPACT WIDGET'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Switch to Buddy playground tab & test cute emotes + separate Playground Page
    await tester.tap(find.text('Buddy'));
    await tester.pump();
    expect(find.text('CUTE EMOTES'), findsOneWidget);

    await tester.tap(find.text('Love'));
    await tester.pump();
    expect(controller.mood, MascotMood.love);

    await tester.tap(find.text('Open Full Slime & Toy Playground Page'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.text('SLIME PLAYGROUND'), findsOneWidget);

    // Switch hand mode to Strike and punch the character directly
    await tester.tap(find.text('🥊 Strike'));
    await tester.pump();
    final arenaCenter =
        tester.getTopLeft(find.byType(SlimeSandbox)) + const Offset(150, 140);
    await tester.tapAt(arenaCenter);
    await tester.pump();
    expect(controller.mood, anyOf(MascotMood.dizzy, MascotMood.angry));

    // Switch hand mode to Scratch and rub across the character
    await tester.tap(find.text('🐾 Scratch'));
    await tester.pump();
    await tester.timedDragFrom(
      arenaCenter,
      const Offset(120, 0),
      const Duration(milliseconds: 200),
    );
    await tester.pump();
    expect(controller.mood, MascotMood.happy);

    // Talk / compliment directly to Nudge
    final playgroundScrollable = find
        .descendant(
          of: find.byType(SlimePlaygroundPage),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.drag(playgroundScrollable, const Offset(0, -260));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextField, 'Say or nag something to Nudge...'),
      'you are cute',
    );
    await tester.tap(find.text('Say'));
    await tester.pump();
    expect(controller.mood, MascotMood.love);

    await tester.tap(find.byTooltip('Back'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();

    // Switch language to Tamil via Settings & verify full Tamil localization
    await tester.tap(find.byTooltip('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('தமிழ் (Tamil)'));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(controller.language, AppLanguage.ta);
    expect(find.text('நட்ஜ்.'), findsOneWidget);
    expect(find.text('இன்று'), findsOneWidget);
    expect(find.text('வேலை'), findsOneWidget);
    expect(find.text('நினைவு'), findsOneWidget);
    expect(find.text('அலாரம்'), findsOneWidget);
    expect(find.text('நண்பன்'), findsOneWidget);

    // Trigger ringing alarm overlay in Tamil
    controller.triggerDemoAlarm();
    await tester.pump();
    expect(find.text('நான் எழுந்திட்டேன் (கத்துறத நிறுத்து)'), findsOneWidget);

    // Dismiss ringing alarm
    await tester.tap(find.text('நான் எழுந்திட்டேன் (கத்துறத நிறுத்து)'));
    await tester.pump();
    expect(controller.mood, MascotMood.celebrate);

    controller.dispose();
  });

  test('Legacy Dec-9 seeded reminders translate cleanly when Tamil is selected', () async {
    HomeWidgetService.disableForTest = true;
    SoundService.disableForTest = true;
    SharedPreferences.setMockInitialValues({
      'nudge_seeded_v1': true,
      'nudge_language_v1': 'ta',
      'nudge_language_chosen_v1': true,
      'nudge_reminders_v1': encodeList<ReminderItem>(
        [
          ReminderItem(
            id: 'legacy_1',
            title: 'Unclench your jaw & drop your shoulders',
            scheduledAt: DateTime.now().subtract(const Duration(days: 5)),
            isCompleted: true,
          ),
          ReminderItem(
            id: 'legacy_2',
            title: 'Stretch like a dramatic housecat',
            scheduledAt: DateTime.now().subtract(const Duration(days: 5)),
            isCompleted: true,
          ),
        ],
        (r) => r.toJson(),
      ),
    });

    final controller = NudgeController();
    await controller.init();
    expect(
      controller.reminders.map((r) => r.title),
      containsAll([
        'தாடையை ரிலாக்ஸ் செஞ்சு தோள்பட்டையைத் தளர்த்து',
        'செல்லப் பூனை மாதிரி சோம்பல் முறிச்சு ஸ்ட்ரெச் பண்ணு',
      ]),
    );
    controller.dispose();
  });
}
