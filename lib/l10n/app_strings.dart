import 'package:flutter/material.dart';
import '../models/nudge_models.dart';

class AppStrings {
  const AppStrings(this.lang);

  final AppLanguage lang;
  bool get ta => lang == AppLanguage.ta;

  String get appTitle => ta ? 'நட்ஜ்' : 'Nudge';
  String get brandPill => ta ? 'நட்ஜ்.' : 'NUDGE.';
  String get pocketAssistant => ta ? 'பாக்கெட் உதவியாளர்' : 'POCKET ASSISTANT';

  // Tooltips & Navigation
  String get widgetsTooltip =>
      ta ? 'ஆண்ட்ராய்டு முகப்பு விட்ஜெட்கள்' : 'Android Home Widgets';
  String get settingsTooltip => ta ? 'அமைப்புகள்' : 'Settings';
  String get backTooltip => ta ? 'பின்னால்' : 'Back';
  String get tapMe => ta ? 'தொடு' : 'TAP ME';
  String get stageGestureHint => ta
      ? 'இழுத்து நசுக்கு • இருமுறை தட்டி சுழற்று • அழுத்தி கிச்சுகிச்சு'
      : 'Drag to squish • Double-tap to flip • Hold to tickle';

  String get navToday => ta ? 'இன்று' : 'Today';
  String get navTodo => ta ? 'வேலை' : 'To-Do';
  String get navNudges => ta ? 'நினைவு' : 'Nudges';
  String get navAlarms => ta ? 'அலாரம்' : 'Alarms';
  String get navBuddy => ta ? 'நண்பன்' : 'Buddy';

  // Command Bar
  String commandHint(bool autoSuggestions) {
    if (ta) {
      return autoSuggestions
          ? 'உதா: "அலாரம் 7:30am" அல்லது "15 நிமிடத்தில் நினைவூட்டு..."'
          : 'வேலை, நினைவூட்டல் அல்லது அலாரம் சேர்...';
    }
    return autoSuggestions
        ? 'Try: "alarm 7:30am" or "remind me in 15m..."'
        : 'Add task, reminder, or alarm...';
  }

  // Due Banner & Stats
  String get plus10m => ta ? '+10நி' : '+10m';
  String get statOpenTasks => ta ? 'பாக்கி வேலை' : 'OPEN TASKS';
  String get statNudges => ta ? 'நினைவூட்டல்' : 'NUDGES';
  String get statSnoozes => ta ? 'தள்ளிவைப்பு' : 'SNOOZES';

  // Section Headers
  String get nextAlarmHeader => ta ? 'அடுத்த அலாரம்' : 'NEXT ALARM';
  String get testRing => ta ? 'சோதனை அடி' : 'Test Ring';
  String get onYourPlate => ta ? 'முடிக்க வேண்டியவை' : 'ON YOUR PLATE';
  String get comingNudges => ta ? 'வரும் நினைவூட்டல்கள்' : 'COMING NUDGES';
  String get addAction => ta ? '+ சேர்' : '+ Add';

  // Empty States
  String get emptyTodayTodos => ta
      ? 'வேலை எதுவும் பாக்கியில்லை! போய் கொண்டாடு அல்லது புது டென்ஷன் தேடு.'
      : 'Nothing left! Go celebrate or invent new stress.';
  String get emptyTodayNudges => ta
      ? 'நினைவூட்டல் எதுவும் இல்லை. வெறும் அதிர்ஷ்டத்தை நம்பி ஓடுறியா?'
      : 'No pending reminders. Living purely on vibes.';
  String get emptyDoneTodos => ta
      ? 'இன்னும் ஒன்னு கூட முடிக்கல. அவசரமில்லை (சரி, கொஞ்சம் அவசரம்தான்).'
      : 'Zero finished tasks yet. No pressure (a little pressure).';
  String get emptyAllTodos => ta
      ? 'பட்டியல் காலி. + அழுத்து அல்லது நட்ஜ் கிட்ட சொல்லு.'
      : 'List is empty. Tap + or tell Nudge what to track.';
  String get emptyReminders => ta
      ? 'நினைவூட்டல் இல்லை. உன் மூளை நினைவாற்றலை ரொம்ப நம்புறியே?'
      : 'No reminders set. Boldly trusting your brain?';
  String get emptyAlarms => ta
      ? 'அலாரம் எதுவும் இல்லை. நேரம் காலம் இல்லாம சுதந்திரப் பறவையா?'
      : 'Zero alarms. Living life completely unscheduled.';

  // Todo Filters
  String get filterAll => ta ? 'எல்லாம்' : 'All';
  String filterActive(int count) =>
      ta ? 'பாக்கி ($count)' : 'Active ($count)';
  String filterDone(int count) =>
      ta ? 'முடிந்தது ($count)' : 'Done ($count)';
  String get sweep => ta ? 'சுத்தம் செய்' : 'Sweep';

  // Reminders Tab
  String sequentialBanner(bool enabled, int minutes) {
    if (ta) {
      return enabled
          ? 'தொடர் இடைவெளி வரிசை செயல்பாட்டில் • ஒவ்வொரு $minutesநி-க்கும்'
          : 'தொடர் இடைவெளி வரிசை நிறுத்தப்பட்டுள்ளது';
    }
    return enabled
        ? 'Sequential routine active • every ${minutes}m'
        : 'Sequential interval routine is off';
  }

  String get quickDrinkWater =>
      ta ? '+ தண்ணீர் குடி (10நி)' : '+ Drink Water (10m)';
  String get quickDrinkWaterBody =>
      ta ? 'ஒரு டம்ளர் தண்ணீர் குடி' : 'Drink a glass of water';
  String get quickEyeBreak => ta ? '+ கண் ஓய்வு (20நி)' : '+ Eye Break (20m)';
  String get quickEyeBreakBody => ta
      ? 'திரையை விட்டு 20 வினாடி தள்ளிப் பார்'
      : 'Look away from screen for 20s';
  String get quickTestNudge => ta ? '+ சோதனை நட்ஜ் (5வி)' : '+ Test Nudge (5s)';
  String get quickTestNudgeBody => ta
      ? 'இருமுறை கண் சிமிட்டு. இது உன் 5-வினாடி சோதனை நட்ஜ்.'
      : 'Blink twice. This is your 5-second test nudge.';

  // Alarms Tab
  String get testAlarmBanner => ta
      ? 'இப்போதே அலாரம் சோதனை செய் (மாஸ்காட் அலறலைப் பார்)'
      : 'Test Ringing Alarm Now (Preview Mascot Meltdown)';

  // Cards & Labels
  String get urgentBadge => ta ? 'அவசரம்' : 'URGENT';
  String get handledBadge => ta ? 'முடிந்தது' : 'HANDLED';
  String get onceLabel => ta ? 'ஒருமுறை' : 'Once';
  String get noAlarmText => ta ? 'அலாரம் இல்லை' : 'NO ALARM';
  String get snoozeTooltip => ta ? '10நி தள்ளிப்போடு' : 'Snooze +10m';
  String get doneTooltip => ta ? 'முடிந்தது' : 'Done';
  String get ringAlarmNowTooltip =>
      ta ? 'இப்போதே அலாரம் அடி' : 'Ring this alarm now';

  String snoozedCountLabel(int count) =>
      ta ? '• $count முறை தள்ளிவைப்பு' : '• snoozed ${count}x';

  String seqBadge(int? step, int interval) => ta
      ? 'வரிசை ${step ?? ''}/5 • $intervalநி'
      : 'SEQ ${step ?? ''}/5 • ${interval}m';

  List<String> get dayLetters => ta
      ? const ['தி', 'செ', 'பு', 'வி', 'வெ', 'ச', 'ஞா']
      : const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  String priorityLabel(TodoPriority p) {
    if (!ta) return p.name.toUpperCase();
    return switch (p) {
      TodoPriority.low => 'குறைவு',
      TodoPriority.normal => 'சாதாரணம்',
      TodoPriority.high => 'அவசரம்',
    };
  }

  String roastName(RoastLevel level) {
    if (!ta) return level.name.toUpperCase();
    return switch (level) {
      RoastLevel.gentle => 'மென்மை',
      RoastLevel.sarcastic => 'நக்கல்',
      RoastLevel.meltdown => 'வெறித்தனம்',
    };
  }

  String roastTag(RoastLevel level) => ta
      ? 'கிண்டல்: ${roastName(level)}'
      : 'ROAST: ${level.name.toUpperCase()}';

  String roastOption(RoastLevel level) =>
      ta ? 'கிண்டல்: ${roastName(level)}' : 'Roast: ${level.name}';

  String periodForHour(int hour) {
    if (!ta) return hour >= 12 ? 'PM' : 'AM';
    if (hour < 12) return 'காலை';
    if (hour < 16) return 'மதியம்';
    if (hour < 19) return 'மாலை';
    return 'இரவு';
  }

  String formatTime(AlarmItem alarm) =>
      '${alarm.formattedTime12} ${periodForHour(alarm.hour)}';

  String formatTimeOfDay(TimeOfDay t) {
    final h12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final mm = t.minute.toString().padLeft(2, '0');
    final hh = h12.toString().padLeft(2, '0');
    return '$hh:$mm ${periodForHour(t.hour)}';
  }

  String formatDateTimeShort(DateTime dt) {
    final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final mm = dt.minute.toString().padLeft(2, '0');
    if (ta) {
      const months = [
        'ஜன',
        'பிப்',
        'மார்',
        'ஏப்',
        'மே',
        'ஜூன்',
        'ஜூலை',
        'ஆக',
        'செப்',
        'அக்',
        'நவ',
        'டிச',
      ];
      return '${months[dt.month - 1]} ${dt.day} • ${periodForHour(dt.hour)} $h12:$mm';
    }
    const enMonths = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final p = dt.hour >= 12 ? 'PM' : 'AM';
    return '${enMonths[dt.month - 1]} ${dt.day} • $h12:$mm $p';
  }

  String relativeReminderLabel(DateTime target) {
    final diff = target.difference(DateTime.now());
    if (diff.isNegative) {
      final mins = diff.inMinutes.abs();
      if (ta) {
        return mins < 1 ? 'இப்போதே நேரம்!' : '$minsநி தாமதம்';
      }
      return mins < 1 ? 'Due right now' : 'Late by ${mins}m';
    }
    if (diff.inMinutes < 1) return ta ? '<1நி-இல்' : 'In <1m';
    if (diff.inMinutes < 60) {
      return ta ? '${diff.inMinutes}நி-இல்' : 'In ${diff.inMinutes}m';
    }
    if (diff.inHours < 24) {
      final h = diff.inHours;
      final m = diff.inMinutes % 60;
      return ta ? '$hம $mநி-இல்' : 'In ${h}h ${m}m';
    }
    final wk = dayLetters[target.weekday - 1];
    final h12 = target.hour % 12 == 0 ? 12 : target.hour % 12;
    final mm = target.minute.toString().padLeft(2, '0');
    return ta
        ? '$wk, ${periodForHour(target.hour)} $h12:$mm'
        : '$wk, $h12:$mm ${periodForHour(target.hour)}';
  }

  // Mascot Mood Badges
  String moodLabel(MascotMood mood) {
    if (!ta) {
      return switch (mood) {
        MascotMood.idle => 'NUDGE • ON DUTY',
        MascotMood.judging => 'SIDE-EYE MODE',
        MascotMood.alarm => 'PANIC SIREN',
        MascotMood.celebrate => 'TINY CLAP',
        MascotMood.sleeping => 'DOZING OFF',
        MascotMood.dramatic => 'MELTED',
        MascotMood.poked => 'BOOPED',
        MascotMood.listening => 'ALL EARS',
        MascotMood.tickled => 'GIGGLING',
        MascotMood.love => 'HEART EYES',
        MascotMood.hyper => 'CAFFEINATED',
        MascotMood.shy => 'BASHFUL',
        MascotMood.angry => 'FUMING MAD',
        MascotMood.happy => 'HAPPY VIBES',
        MascotMood.laugh => 'CRACKING UP',
        MascotMood.dizzy => 'BONKED',
      };
    }
    return switch (mood) {
      MascotMood.idle => 'நட்ஜ் • பணியில்',
      MascotMood.judging => 'ஓரக்கண் பார்வை',
      MascotMood.alarm => 'அபாய சங்கு',
      MascotMood.celebrate => 'குட்டி கைதட்டல்',
      MascotMood.sleeping => 'தூக்கம் சொக்குது',
      MascotMood.dramatic => 'உருகிப் போனேன்',
      MascotMood.poked => 'குத்து வாங்குனேன்',
      MascotMood.listening => 'கூர்ந்து கேட்கிறேன்',
      MascotMood.tickled => 'களுக் சிரிப்பு',
      MascotMood.love => 'காதல் கண்கள்',
      MascotMood.hyper => 'காபி வெறி',
      MascotMood.shy => 'வெட்கம் வெட்கம்',
      MascotMood.angry => 'கொலை காண்டு',
      MascotMood.happy => 'சந்தோஷ மூட்',
      MascotMood.laugh => 'வயிறு குலுங்க சிரிப்பு',
      MascotMood.dizzy => 'மண்டை சுத்துது',
    };
  }

  String buddyBadge(MascotMood mood) {
    if (!ta) return mood.name.toUpperCase();
    return moodLabel(mood);
  }

  // Alarm Ring Overlay
  String alarmRingingHeader(RoastLevel roast) => ta
      ? 'அலாரம் அலறுது • ${roastName(roast)} நிலை'
      : 'ALARM RINGING • ${roast.name.toUpperCase()} MODE';

  String alarmSnoozeButton(int snoozeCount) {
    if (!ta) {
      return switch (snoozeCount) {
        0 => 'Snooze 5 min',
        1 => 'Snooze again? Really?',
        2 => 'Last warning. Snooze?',
        _ => 'Fine. +5m reminder',
      };
    }
    return switch (snoozeCount) {
      0 => '5 நிமிடம் தள்ளிப்போடு',
      1 => 'மறுபடியுமா? கொஞ்சம் மனசாட்சி இருக்கா?',
      2 => 'கடைசி வார்னிங். தள்ளிப்போடவா?',
      _ => 'சரி போ. +5நி நினைவூட்டல்',
    };
  }

  String get alarmDismissButton =>
      ta ? 'நான் எழுந்திட்டேன் (கத்துறத நிறுத்து)' : 'I AM AWAKE (STOP YELLING)';

  // Quick Add Sheet
  String get tabTodo => ta ? 'வேலை' : 'To-Do';
  String get tabReminder => ta ? 'நினைவூட்டல்' : 'Reminder';
  String get tabAlarm => ta ? 'அலாரம்' : 'Alarm';

  String quickAddHint(int tab) {
    if (!ta) {
      return tab == 0
          ? 'What needs doing?'
          : (tab == 1 ? 'What should I bug you about?' : 'Alarm label (optional)');
    }
    return tab == 0
        ? 'என்ன வேலை முடிக்கணும்?'
        : (tab == 1
            ? 'எதைப் பத்தி நான் உன்னை நச்சரிக்கணும்?'
            : 'அலாரம் பெயர் (விருப்பம்)');
  }

  String quickAddSubmit(int tab) {
    if (!ta) {
      return tab == 0 ? 'ADD TO-DO' : (tab == 1 ? 'SCHEDULE NUDGE' : 'ARM ALARM');
    }
    return tab == 0
        ? 'வேலை சேர்'
        : (tab == 1 ? 'நினைவூட்டல் வை' : 'அலாரம் வை');
  }

  String reminderPresetChip(int mins) {
    if (ta) return mins == 60 ? '1ம-இல்' : '$minsநி-இல்';
    return mins == 60 ? 'In 1h' : 'In ${mins}m';
  }

  String get pickTime => ta ? 'நேரம் தேர்ந்தெடு' : 'Pick time';
  String get defaultReminderTitle => ta ? 'விரைவு நினைவூட்டல்' : 'Quick check-in';
  String get defaultAlarmLabel =>
      ta ? 'எழுந்து நடிக்க ஆரம்பிப்போம்' : 'Rise and mildly shine';

  // Buddy Tab & Emotes
  String get openPlaygroundTitle => ta
      ? 'முழு ஸ்லைம் & பொம்மை மைதானம் திற'
      : 'Open Full Slime & Toy Playground Page';
  String get openPlaygroundSubtitle => ta
      ? 'இழு, வீசு, சொறி, குத்து, பொம்மை போட்டு நட்ஜ் கூட பேசு'
      : 'Stretch, fling, scratch, punch, drag toys & talk to Nudge';
  String vibeLabel(int percent) =>
      ta ? 'நட்பு $percent%' : 'VIBE $percent%';
  String get cuteEmotesHeader => ta ? 'கியூட் முகபாவனைகள்' : 'CUTE EMOTES';

  String get emoteHappy => ta ? 'சந்தோஷம்' : 'Happy';
  String get emoteSmile => ta ? 'புன்னகை' : 'Smile';
  String get emoteLaugh => ta ? 'சிரிப்பு' : 'Laugh';
  String get emoteAngry => ta ? 'கோபம்' : 'Angry';
  String get emoteLove => ta ? 'காதல்' : 'Love';
  String get emoteShy => ta ? 'வெட்கம்' : 'Shy';
  String get emoteGiggle => ta ? 'கிளுகிளுப்பு' : 'Giggle';
  String get emoteSleepy => ta ? 'தூக்கம்' : 'Sleepy';

  // Slime Playground Page & Sandbox
  String get slimePlaygroundTitle => ta ? 'ஸ்லைம் மைதானம்' : 'SLIME PLAYGROUND';
  String get happinessMeter => ta ? 'சந்தோஷம்' : 'HAPPINESS';
  String get rageMeter => ta ? 'கோப மீட்டர்' : 'RAGE METER';
  String get handSlime => ta ? '🫧 ஸ்லைம் இழு' : '🫧 Slime Pull';
  String get handScratch => ta ? '🐾 சொறி' : '🐾 Scratch';
  String get handPunch => ta ? '🥊 அடி' : '🥊 Strike';
  String get talkHint =>
      ta ? 'நட்ஜ் கிட்ட எதாவது பேசு / நச்சரி...' : 'Say or nag something to Nudge...';
  String get sayButton => ta ? 'சொல்லு' : 'Say';
  String get tryExpressionHeader =>
      ta ? 'முகபாவனை மாற்றிப் பார்' : 'TRY AN EXPRESSION';
  String get dragToysHeader =>
      ta ? 'பொம்மைகளை இழுத்து பிளாப் மேல போடு' : 'DRAG TOYS ONTO THE BLOB';

  String get toyCookie => ta ? 'பிஸ்கட்' : 'Cookie';
  String get toyCoffee => ta ? 'காபி' : 'Espresso';
  String get toyFeather => ta ? 'இறகு' : 'Feather';
  String get toyPunch => ta ? 'குத்து' : 'Punch';
  String get toyNag => ta ? 'நச்சரி' : 'Nag';
  String get toyIce => ta ? 'ஐஸ்' : 'Chill';

  String handModeHint(String mode) {
    if (!ta) {
      return switch (mode) {
        'slime' => 'SLIME HANDS • Pull, knead, or fling off walls',
        'scratch' => 'SCRATCH HANDS • Rub back & forth to pet',
        _ => 'STRIKE HANDS • Tap or swipe fast to bonk',
      };
    }
    return switch (mode) {
      'slime' => 'ஸ்லைம் கை • இழு, பிசை, சுவரில் வீசி அடி',
      'scratch' => 'சொறி கை • முன்னும் பின்னும் தேய்த்து கொஞ்சு',
      _ => 'அடி கை • தட்டு அல்லது வேகமா ஸ்வைப் பண்ணி மோது',
    };
  }

  String burstText(String key) {
    if (!ta) return key;
    return switch (key) {
      'BOING!' => 'பாய்ங்!',
      'POW!' => 'படார்!',
      'SMACK!' => 'டமால்!',
      'SCRITCH!' => 'சொறி சொறி!',
      'PURR~' => 'ம்ம்ம்~',
      'WHACK!' => 'சப்பார்!',
      'HEHE!' => 'ஹீஹீ!',
      'BLAH!' => 'லொள்ளு!',
      'CRONCH!' => 'கரக்!',
      'SLURP!' => 'உறிஞ்சு!',
      'KO POW!' => 'நாக் அவுட்!',
      'TICKLE!' => 'கிச்சு!',
      'NAG!!' => 'நச் நச்!!',
      'BRRR ❄' => 'ஜில்லு ❄',
      _ => key,
    };
  }

  // Settings Sheet
  String get settingsHeader => ta ? 'அமைப்புகள்' : 'SETTINGS';
  String get languageSettingTitle =>
      ta ? 'மொழி (தமிழ் / English)' : 'Language (தமிழ் / English)';
  String get languageSettingSubtitle => ta
      ? 'முழு செயலியையும் தமிழ் அல்லது ஆங்கிலத்தில் பயன்படுத்து.'
      : 'Switch every word, message & alarm between English and Tamil.';

  String get soundSettingTitle => ta ? 'ஒலி விளைவுகள்' : 'Sound Effects';
  String get soundSettingSubtitle => ta
      ? 'அலாரம், நினைவூட்டல் சத்தம் மற்றும் ஸ்லைம் பொம்மை ஒலிகள்.'
      : 'Alarms, reminder chimes, and squishy slime toy audio.';

  String get autoSuggestionsTitle =>
      ta ? 'தானியங்கி பரிந்துரைகள்' : 'Automated Suggestions';
  String get autoSuggestionsSubtitle => ta
      ? 'விரைவு நட்ஜ் பட்டன்கள், டைப்பிங் குறிப்புகள் & நேரடி ரியாக்ஷன்.'
      : 'Quick nudge chips, command-bar hints, and live typing suggestions.';

  String get seqRemindersTitle =>
      ta ? 'தொடர் இடைவெளி நினைவூட்டல்கள்' : 'Sequential Interval Reminders';
  String get seqRemindersSubtitle => ta
      ? 'அடிப்படை ஆரோக்கிய வரிசை: தண்ணீர் → கண் → தோரணை → ஸ்ட்ரெச் → மூச்சு.'
      : 'Basic wellness chain: Water → Eyes → Posture → Stretch → Breath.';

  String get intervalHeader =>
      ta ? 'நினைவூட்டல்களுக்கு இடைவெளி' : 'INTERVAL BETWEEN NUDGES';
  String intervalChip(int mins) => ta ? '$minsநி' : '${mins}m';
  String get restartSeqBtn =>
      ta ? 'இப்போதே வரிசையை மீண்டும் தொடங்கு' : 'RESTART SEQUENCE FROM NOW';

  String get sassSettingTitle =>
      ta ? 'நக்கல் மாஸ்காட் கிண்டல்' : 'Deadpan Mascot Sass';
  String get sassSettingSubtitle => ta
      ? 'கிண்டலான வாழ்த்து & ஓரக்கண் பார்வை (சாதாரண எண்ணிக்கைக்கு அணை).'
      : 'Sarcastic greetings & side-eye mode (turn off for calm counts).';

  String get darkModeTitle => ta ? 'இருண்ட திரை' : 'Dark Mode';
  String get darkModeSubtitle => ta
      ? 'வெளிர் காகிதம் மற்றும் கருப்பு தீம் இடையே மாற்று.'
      : 'Switch between warm paper and matte charcoal.';

  String get previewWidgetsBtn => ta
      ? 'ஆண்ட்ராய்டு முகப்பு விட்ஜெட்கள் (2×2 & 4×2)'
      : 'PREVIEW ANDROID HOME WIDGETS (2×2 & 4×2)';

  // Widget Preview Sheet
  String get androidWidgetsHeader =>
      ta ? 'ஆண்ட்ராய்டு முகப்பு விட்ஜெட்கள்' : 'ANDROID HOME WIDGETS';
  String get androidWidgetsSubtitle => ta
      ? 'நேரடி முன்னோட்டம் — விட்ஜெட்டுக்குள்ளேயே பிளாபைத் தட்டு அல்லது வேலையை முடி.'
      : 'Interactive preview — tap the blob or check a task right inside either widget.';
  String get widget4x2Header =>
      ta ? '4×2 உதவியாளர் விட்ஜெட்' : '4×2 ASSISTANT WIDGET';
  String get widget2x2Header =>
      ta ? '2×2 சிறிய விட்ஜெட்' : '2×2 COMPACT WIDGET';
  String get pinToHome => ta ? 'முகப்பில் இணை' : 'PIN TO HOME';
  String widgetTodoBadge(int count) => ta ? '$count வேலை' : '$count TODO';
  String get widgetZeroTasks =>
      ta ? 'வேலை எதுவும் இல்ல! போய் காத்து வாங்கு.' : 'Zero tasks! Go touch grass.';
  String widgetBottomTip(bool isAndroid) {
    if (ta) {
      return isAndroid
          ? 'டிப்ஸ்: முகப்புத் திரையை அழுத்திப் பிடி → Widgets → நட்ஜ், அல்லது மேலே இணை.'
          : 'ஆண்ட்ராய்டு போனில் முகப்புத் திரையை அழுத்திப் பிடித்து → Widgets → நட்ஜ் வழியாக 2×2 அல்லது 4×2 இணைக்கலாம்.';
    }
    return isAndroid
        ? 'Tip: Long-press your Android home screen → Widgets → Nudge, or tap Pin above.'
        : 'On an Android phone, long-press your home screen → Widgets → Nudge to pin either 2×2 or 4×2.';
  }

  // Notifications
  String get notificationReminderTitle =>
      ta ? 'நட்ஜ் நினைவூட்டல்' : 'Nudge Reminder';
  String notificationAlarmTitle(AlarmItem alarm) => ta
      ? 'அலாரம் • ${formatTime(alarm)}'
      : 'ALARM • ${alarm.formattedTime12} ${alarm.period}';
}
