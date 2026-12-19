import 'dart:convert';

enum AppLanguage { en, ta }

enum TodoPriority { low, normal, high }

enum RoastLevel { gentle, sarcastic, meltdown }

enum MascotMood {
  idle,
  judging,
  alarm,
  celebrate,
  sleeping,
  dramatic,
  poked,
  listening,
  tickled,
  love,
  hyper,
  shy,
  angry,
  happy,
  laugh,
  dizzy,
}

class TodoItem {
  TodoItem({
    required this.id,
    required this.title,
    this.isDone = false,
    this.priority = TodoPriority.normal,
    this.tag = 'General',
    required this.createdAt,
    this.completedAt,
  });

  final String id;
  final String title;
  final bool isDone;
  final TodoPriority priority;
  final String tag;
  final DateTime createdAt;
  final DateTime? completedAt;

  TodoItem copyWith({
    String? id,
    String? title,
    bool? isDone,
    TodoPriority? priority,
    String? tag,
    DateTime? createdAt,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return TodoItem(
      id: id ?? this.id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
      priority: priority ?? this.priority,
      tag: tag ?? this.tag,
      createdAt: createdAt ?? this.createdAt,
      completedAt:
          clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isDone': isDone,
        'priority': priority.name,
        'tag': tag,
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory TodoItem.fromJson(Map<String, dynamic> json) => TodoItem(
        id: json['id'] as String,
        title: json['title'] as String,
        isDone: json['isDone'] as bool? ?? false,
        priority: TodoPriority.values.firstWhere(
          (e) => e.name == json['priority'],
          orElse: () => TodoPriority.normal,
        ),
        tag: json['tag'] as String? ?? 'General',
        createdAt: DateTime.parse(json['createdAt'] as String),
        completedAt: json['completedAt'] != null
            ? DateTime.parse(json['completedAt'] as String)
            : null,
      );
}

class ReminderItem {
  ReminderItem({
    required this.id,
    required this.title,
    required this.scheduledAt,
    this.isCompleted = false,
    this.snoozeCount = 0,
    this.notified = false,
    this.isSequential = false,
    this.sequenceStep,
    this.intervalMinutes,
  });

  final String id;
  final String title;
  final DateTime scheduledAt;
  final bool isCompleted;
  final int snoozeCount;
  final bool notified;
  final bool isSequential;
  final int? sequenceStep;
  final int? intervalMinutes;

  bool get isOverdue =>
      !isCompleted && DateTime.now().isAfter(scheduledAt);

  ReminderItem copyWith({
    String? id,
    String? title,
    DateTime? scheduledAt,
    bool? isCompleted,
    int? snoozeCount,
    bool? notified,
    bool? isSequential,
    int? sequenceStep,
    int? intervalMinutes,
  }) {
    return ReminderItem(
      id: id ?? this.id,
      title: title ?? this.title,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      isCompleted: isCompleted ?? this.isCompleted,
      snoozeCount: snoozeCount ?? this.snoozeCount,
      notified: notified ?? this.notified,
      isSequential: isSequential ?? this.isSequential,
      sequenceStep: sequenceStep ?? this.sequenceStep,
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'scheduledAt': scheduledAt.toIso8601String(),
        'isCompleted': isCompleted,
        'snoozeCount': snoozeCount,
        'notified': notified,
        'isSequential': isSequential,
        'sequenceStep': sequenceStep,
        'intervalMinutes': intervalMinutes,
      };

  factory ReminderItem.fromJson(Map<String, dynamic> json) => ReminderItem(
        id: json['id'] as String,
        title: json['title'] as String,
        scheduledAt: DateTime.parse(json['scheduledAt'] as String),
        isCompleted: json['isCompleted'] as bool? ?? false,
        snoozeCount: json['snoozeCount'] as int? ?? 0,
        notified: json['notified'] as bool? ?? false,
        isSequential: json['isSequential'] as bool? ?? false,
        sequenceStep: json['sequenceStep'] as int?,
        intervalMinutes: json['intervalMinutes'] as int?,
      );
}

class AlarmItem {
  AlarmItem({
    required this.id,
    required this.hour,
    required this.minute,
    required this.label,
    this.isEnabled = true,
    this.repeatDays = const <int>{},
    this.roastLevel = RoastLevel.sarcastic,
    this.snoozeCount = 0,
  });

  final String id;
  final int hour; // 0-23
  final int minute; // 0-59
  final String label;
  final bool isEnabled;
  /// 1 = Mon .. 7 = Sun. Empty means one-time alarm.
  final Set<int> repeatDays;
  final RoastLevel roastLevel;
  final int snoozeCount;

  String get formattedTime24 =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  String get formattedTime12 {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    return '${h.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }

  String get period => hour >= 12 ? 'PM' : 'AM';

  DateTime nextOccurrence([DateTime? from]) {
    final now = from ?? DateTime.now();
    var candidate = DateTime(now.year, now.month, now.day, hour, minute);

    if (repeatDays.isEmpty) {
      if (!candidate.isAfter(now)) {
        candidate = candidate.add(const Duration(days: 1));
      }
      return candidate;
    }

    for (var offset = 0; offset < 8; offset++) {
      final day = candidate.add(Duration(days: offset));
      if (repeatDays.contains(day.weekday) && day.isAfter(now)) {
        return day;
      }
    }
    return candidate.add(const Duration(days: 1));
  }

  AlarmItem copyWith({
    String? id,
    int? hour,
    int? minute,
    String? label,
    bool? isEnabled,
    Set<int>? repeatDays,
    RoastLevel? roastLevel,
    int? snoozeCount,
  }) {
    return AlarmItem(
      id: id ?? this.id,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      label: label ?? this.label,
      isEnabled: isEnabled ?? this.isEnabled,
      repeatDays: repeatDays ?? this.repeatDays,
      roastLevel: roastLevel ?? this.roastLevel,
      snoozeCount: snoozeCount ?? this.snoozeCount,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'hour': hour,
        'minute': minute,
        'label': label,
        'isEnabled': isEnabled,
        'repeatDays': repeatDays.toList(),
        'roastLevel': roastLevel.name,
        'snoozeCount': snoozeCount,
      };

  factory AlarmItem.fromJson(Map<String, dynamic> json) => AlarmItem(
        id: json['id'] as String,
        hour: json['hour'] as int,
        minute: json['minute'] as int,
        label: json['label'] as String? ?? 'Wake up',
        isEnabled: json['isEnabled'] as bool? ?? true,
        repeatDays: ((json['repeatDays'] as List<dynamic>?) ?? [])
            .map((e) => e as int)
            .toSet(),
        roastLevel: RoastLevel.values.firstWhere(
          (e) => e.name == json['roastLevel'],
          orElse: () => RoastLevel.sarcastic,
        ),
        snoozeCount: json['snoozeCount'] as int? ?? 0,
      );
}

String encodeList<T>(List<T> items, Map<String, dynamic> Function(T) toJson) =>
    jsonEncode(items.map(toJson).toList());
