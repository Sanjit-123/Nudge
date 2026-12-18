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
  /// Parses natural assistant phrasing into a Todo, Reminder, or Alarm.
  static ParsedCommand parse(String rawInput) {
    var input = rawInput.trim();
    if (input.isEmpty) {
      return const ParsedCommand(type: ParsedIntentType.todo, title: '');
    }

    // Priority flag detection (!high, !urgent, !low)
    var priority = TodoPriority.normal;
    if (RegExp(r'\s*!(high|urgent)\b', caseSensitive: false).hasMatch(input)) {
      priority = TodoPriority.high;
      input = input
          .replaceAll(RegExp(r'\s*!(high|urgent)\b', caseSensitive: false), '')
          .trim();
    } else if (RegExp(r'\s*!low\b', caseSensitive: false).hasMatch(input)) {
      priority = TodoPriority.low;
      input = input
          .replaceAll(RegExp(r'\s*!low\b', caseSensitive: false), '')
          .trim();
    }

    final lower = input.toLowerCase();

    // 1) Alarm detection: "alarm ...", "wake me up at ..."
    if (lower.startsWith('alarm') ||
        lower.startsWith('wake me') ||
        lower.contains('set alarm') ||
        lower.contains('set an alarm')) {
      final timeMatch = _extractClockTime(input);
      if (timeMatch != null) {
        final cleanedTitle = _cleanRemainder(
          input,
          timeMatch.matchedText,
          prefixes: ['set an alarm', 'set alarm', 'alarm', 'wake me up', 'wake me', 'at', 'for'],
        );
        return ParsedCommand(
          type: ParsedIntentType.alarm,
          title: cleanedTitle.isEmpty ? 'Wake up' : cleanedTitle,
          hour: timeMatch.hour,
          minute: timeMatch.minute,
        );
      }
    }

    // 2) Relative reminder: "remind me in 10 mins to stretch", "in 2 hours call mom"
    final relMatch = RegExp(
      r'\b(?:in\s+)?(\d+)\s*(s|sec|secs|second|seconds|m|min|mins|minute|minutes|h|hr|hrs|hour|hours)\b',
      caseSensitive: false,
    ).firstMatch(input);
    if (relMatch != null &&
        (lower.contains('remind') ||
            lower.contains('nudge') ||
            lower.startsWith('in '))) {
      final amount = int.tryParse(relMatch.group(1) ?? '') ?? 10;
      final unit = (relMatch.group(2) ?? 'm').toLowerCase();
      final duration = unit.startsWith('s')
          ? Duration(seconds: amount)
          : unit.startsWith('h')
              ? Duration(hours: amount)
              : Duration(minutes: amount);
      final cleanedTitle = _cleanRemainder(
        input,
        relMatch.group(0) ?? '',
        prefixes: ['remind me to', 'remind me', 'nudge me to', 'nudge me', 'to', 'about'],
      );
      return ParsedCommand(
        type: ParsedIntentType.reminder,
        title: cleanedTitle.isEmpty ? 'Check in' : cleanedTitle,
        scheduledAt: DateTime.now().add(duration),
      );
    }

    // 3) Clock-time reminder: "remind me at 5:30 pm call mom"
    if (lower.startsWith('remind') || lower.startsWith('nudge')) {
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
          prefixes: ['remind me to', 'remind me', 'nudge me to', 'nudge me', 'at', 'to', 'about'],
        );
        return ParsedCommand(
          type: ParsedIntentType.reminder,
          title: cleanedTitle.isEmpty ? 'Scheduled nudge' : cleanedTitle,
          scheduledAt: dt,
        );
      }
      // Fallback: reminder in 30 mins if user explicitly wrote "remind me ..."
      final cleanedTitle = _cleanRemainder(
        input,
        '',
        prefixes: ['remind me to', 'remind me', 'nudge me to', 'nudge me'],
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
      prefixes: ['todo:', 'todo', 'add task', 'task:'],
    );
    return ParsedCommand(
      type: ParsedIntentType.todo,
      title: todoTitle.isEmpty ? input : todoTitle,
      priority: priority,
    );
  }

  static _ClockMatch? _extractClockTime(String input) {
    final regex = RegExp(
      r'\b(\d{1,2})(?::(\d{2}))?\s*(am|pm)?\b',
      caseSensitive: false,
    );
    for (final match in regex.allMatches(input)) {
      final rawHour = int.tryParse(match.group(1) ?? '');
      final rawMin = int.tryParse(match.group(2) ?? '0') ?? 0;
      final meridiem = match.group(3)?.toLowerCase();
      // Require either ":mm" or "am/pm" so plain numbers like "2 apples" don't false-trigger.
      if (match.group(2) == null && meridiem == null) continue;
      if (rawHour == null || rawMin < 0 || rawMin > 59) continue;

      var hour = rawHour;
      if (meridiem != null) {
        if (hour < 1 || hour > 12) continue;
        if (meridiem == 'pm' && hour != 12) hour += 12;
        if (meridiem == 'am' && hour == 12) hour = 0;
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
