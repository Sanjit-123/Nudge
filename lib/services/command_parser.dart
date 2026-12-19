import '../models/nudge_models.dart';

enum ParsedIntentType { todo, reminder, alarm }

class ParsedCommand {
  const ParsedCommand({
    required this.type,
    required this.title,
    this.priority = TodoPriority.normal,
    this.scheduledAt,
    this.hour,
    this.minute,
  });

  final ParsedIntentType type;
  final String title;
  final TodoPriority priority;
  final DateTime? scheduledAt;
  final int? hour;
  final int? minute;
}

class CommandParser {
  /// Parses natural assistant phrasing (English or Tamil) into a Todo, Reminder, or Alarm.
  static ParsedCommand parse(
    String rawInput, {
    AppLanguage lang = AppLanguage.en,
  }) {
    var input = rawInput.trim();
    if (input.isEmpty) {
      return const ParsedCommand(type: ParsedIntentType.todo, title: '');
    }

    final ta = lang == AppLanguage.ta;

    // Priority flag detection (!high, !urgent, !அவசரம், !low, !குறைவு)
    var priority = TodoPriority.normal;
    final highPriorityRegex =
        RegExp(r'\s*(?:!(high|urgent)|!அவசரம்)', caseSensitive: false);
    final lowPriorityRegex =
        RegExp(r'\s*(?:!low|!குறைவு)', caseSensitive: false);
    if (highPriorityRegex.hasMatch(input)) {
      priority = TodoPriority.high;
      input = input.replaceAll(highPriorityRegex, '').trim();
    } else if (lowPriorityRegex.hasMatch(input)) {
      priority = TodoPriority.low;
      input = input.replaceAll(lowPriorityRegex, '').trim();
    }

    final lower = input.toLowerCase();

    // 1) Alarm detection: English + Tamil keywords
    if (lower.startsWith('alarm') ||
        lower.startsWith('wake me') ||
        lower.contains('set alarm') ||
        lower.contains('set an alarm') ||
        input.contains('அலாரம்') ||
        input.contains('எழுப்பு')) {
      final timeMatch = _extractClockTime(input);
      if (timeMatch != null) {
        final cleanedTitle = _cleanRemainder(
          input,
          timeMatch.matchedText,
          prefixes: const [
            'set an alarm',
            'set alarm',
            'alarm',
            'wake me up',
            'wake me',
            'at',
            'for',
            'அலாரம் வை',
            'அலாரம்',
            'எழுப்பு',
          ],
        );
        return ParsedCommand(
          type: ParsedIntentType.alarm,
          title: cleanedTitle.isEmpty
              ? (ta ? 'எழுந்திரு' : 'Wake up')
              : cleanedTitle,
          hour: timeMatch.hour,
          minute: timeMatch.minute,
        );
      }
    }

    // 2) Relative reminder: English or Tamil durations
    final relMatch = RegExp(
      r'(?:^|\s)(?:in\s+)?(\d+)\s*(வினாடிகள்|வினாடி|வி|நிமிடங்கள்|நிமிடத்தில்|நிமிடம்|நி|மணி\s*நேரத்தில்|மணியில்|மணி|ம|seconds|second|secs|sec|s|minutes|minute|mins|min|m|hours|hour|hrs|hr|h)(?=\s|$|[,.!?])',
      caseSensitive: false,
    ).firstMatch(input);
    if (relMatch != null &&
        (lower.contains('remind') ||
            lower.contains('nudge') ||
            lower.startsWith('in ') ||
            input.contains('நினைவூட்ட') ||
            input.contains('நினைவு') ||
            input.contains('நட்ஜ்') ||
            input.contains('நிமிட') ||
            input.contains('மணி') ||
            input.contains('வினாடி'))) {
      final amount = int.tryParse(relMatch.group(1) ?? '') ?? 10;
      final unit = (relMatch.group(2) ?? 'm').toLowerCase();
      final isSeconds = unit.startsWith('s') || unit.startsWith('வி');
      final isHours = unit.startsWith('h') || unit.startsWith('ம');
      final duration = isSeconds
          ? Duration(seconds: amount)
          : isHours
              ? Duration(hours: amount)
              : Duration(minutes: amount);
      final cleanedTitle = _cleanRemainder(
        input,
        relMatch.group(0) ?? '',
        prefixes: const [
          'remind me to',
          'remind me',
          'nudge me to',
          'nudge me',
          'to',
          'about',
          'நினைவூட்டு',
          'நினைவூட்டல்',
          'நினைவு',
          'நட்ஜ்',
        ],
      );
      return ParsedCommand(
        type: ParsedIntentType.reminder,
        title: cleanedTitle.isEmpty
            ? (ta ? 'சிறு நினைவூட்டல்' : 'Check in')
            : cleanedTitle,
        scheduledAt: DateTime.now().add(duration),
      );
    }

    // 3) Clock-time reminder
    if (lower.startsWith('remind') ||
        lower.startsWith('nudge') ||
        input.contains('நினைவூட்ட') ||
        input.contains('நினைவு')) {
      final timeMatch = _extractClockTime(input);
      if (timeMatch != null) {
        final now = DateTime.now();
        var dt = DateTime(
          now.year,
          now.month,
          now.day,
          timeMatch.hour,
          timeMatch.minute,
        );
        if (!dt.isAfter(now)) {
          dt = dt.add(const Duration(days: 1));
        }
        final cleanedTitle = _cleanRemainder(
          input,
          timeMatch.matchedText,
          prefixes: const [
            'remind me to',
            'remind me',
            'nudge me to',
            'nudge me',
            'at',
            'to',
            'about',
            'நினைவூட்டு',
            'நினைவூட்டல்',
            'நினைவு',
          ],
        );
        return ParsedCommand(
          type: ParsedIntentType.reminder,
          title: cleanedTitle.isEmpty
              ? (ta ? 'நினைவூட்டல்' : 'Scheduled nudge')
              : cleanedTitle,
          scheduledAt: dt,
        );
      }
      final cleanedTitle = _cleanRemainder(
        input,
        '',
        prefixes: const [
          'remind me to',
          'remind me',
          'nudge me to',
          'nudge me',
          'நினைவூட்டு',
          'நினைவூட்டல்',
          'நினைவு',
        ],
      );
      return ParsedCommand(
        type: ParsedIntentType.reminder,
        title: cleanedTitle.isEmpty ? input : cleanedTitle,
        scheduledAt: DateTime.now().add(const Duration(minutes: 30)),
      );
    }

    // 4) Default -> Todo item
    final todoTitle = _cleanRemainder(
      input,
      '',
      prefixes: const [
        'todo:',
        'todo',
        'add task',
        'task:',
        'வேலை:',
        'வேலை',
      ],
    );
    return ParsedCommand(
      type: ParsedIntentType.todo,
      title: todoTitle.isEmpty ? input : todoTitle,
      priority: priority,
    );
  }

  static _ClockMatch? _extractClockTime(String input) {
    final regex = RegExp(
      r'(?:^|\s)(\d{1,2})(?::(\d{2}))?\s*(am|pm|காலை|மதியம்|மாலை|இரவு)?(?=\s|$|[,.!?])',
      caseSensitive: false,
    );
    for (final match in regex.allMatches(input)) {
      final rawHour = int.tryParse(match.group(1) ?? '');
      final rawMin = int.tryParse(match.group(2) ?? '0') ?? 0;
      final meridiem = match.group(3)?.toLowerCase();
      if (match.group(2) == null && meridiem == null) continue;
      if (rawHour == null || rawMin < 0 || rawMin > 59) continue;

      var hour = rawHour;
      if (meridiem != null) {
        if (hour < 1 || hour > 12) continue;
        final isPm = meridiem == 'pm' ||
            meridiem == 'மதியம்' ||
            meridiem == 'மாலை' ||
            meridiem == 'இரவு';
        final isAm = meridiem == 'am' || meridiem == 'காலை';
        if (isPm && hour != 12) hour += 12;
        if (isAm && hour == 12) hour = 0;
      } else if (hour > 23) {
        continue;
      }
      return _ClockMatch(
        hour: hour,
        minute: rawMin,
        matchedText: match.group(0) ?? '',
      );
    }
    return null;
  }

  static String _cleanRemainder(
    String input,
    String timeToken, {
    required List<String> prefixes,
  }) {
    var out = input;
    if (timeToken.isNotEmpty) {
      out = out.replaceFirst(timeToken, ' ');
    }
    out = out.replaceAll(RegExp(r'\s+'), ' ').trim();
    var changed = true;
    while (changed) {
      changed = false;
      final lower = out.toLowerCase();
      for (final prefix in prefixes) {
        if (lower == prefix) {
          out = '';
          changed = true;
          break;
        }
        if (lower.startsWith('$prefix ')) {
          out = out.substring(prefix.length).trim();
          changed = true;
          break;
        }
      }
    }
    if (out.isEmpty) return '';
    return out[0].toUpperCase() + out.substring(1);
  }
}

class _ClockMatch {
  const _ClockMatch({
    required this.hour,
    required this.minute,
    required this.matchedText,
  });
  final int hour;
  final int minute;
  final String matchedText;
}
