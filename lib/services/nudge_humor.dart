import 'dart:math';
import '../l10n/app_strings.dart';
import '../models/nudge_models.dart';

class NudgeHumor {
  static final _rng = Random();

  static String _pick(List<String> options) =>
      options[_rng.nextInt(options.length)];

  static String greetingForHour(
    int hour,
    int openTodos,
    int overdueCount, {
    AppLanguage lang = AppLanguage.en,
  }) {
    if (lang == AppLanguage.ta) {
      if (overdueCount > 0) {
        return '$overdueCount நினைவூட்டல் நேரம் தாண்டிப் போச்சு. எனக்கு கோபம் இல்ல... ஆனா ரொம்ப ஏமாற்றம்.';
      }
      if (hour < 6) {
        return 'இந்த நடுராத்திரியில எதுக்கு முழிச்சிருக்கோம்? தூக்கம் வரலன்னா ரெண்டு தடவை கண் சிமிட்டு.';
      }
      if (hour < 12) {
        return openTodos == 0
            ? 'காலை வணக்கம். வேலை பூஜ்ஜியம். ஒன்னு நீ பெரிய சாதனையாளன், இல்லன்னா நிஜத்தை மறந்திட்ட.'
            : 'காலை வணக்கம். $openTodos வேலை காத்திருக்கு. முதல்ல காபி, அப்புறம் பதட்டம்.';
      }
      if (hour < 17) {
        return openTodos == 0
            ? 'மதிய ரிப்போர்ட்: இன்னைக்கு ரொம்ப சந்தேகப்படும்படி சுறுசுறுப்பா இருக்கியே?'
            : 'இன்னும் $openTodos வேலை பாக்கி இருக்கு. தள்ளிப்போட இன்னும் நிறைய நேரம் இருக்கு, கவலைப்படாத.';
      }
      if (hour < 22) {
        return openTodos == 0
            ? 'மாலை வணக்கம். எல்லா வேலையும் முடிஞ்சுது. போய் வெளில காத்து வாங்கு.'
            : 'மாலை வணக்கம். உன் பட்டியல்ல இன்னும் $openTodos வேலை உயிரோட இருக்கு.';
      }
      return 'ராத்திரி 10 மணி ஆச்சு. நாளைக்கு உள்ள நீ வாழ்க்கையைப் பார்த்துக்குவன்னு நடிப்போம்.';
    }

    if (overdueCount > 0) {
      return 'You have $overdueCount overdue nudge${overdueCount > 1 ? 's' : ''}. I am not mad, just deeply disappointed.';
    }
    if (hour < 6) {
      return 'Why are we awake at this hour? Blink twice if it is insomnia.';
    }
    if (hour < 12) {
      return openTodos == 0
          ? 'Morning. Zero tasks. Either you are thriving or ignoring reality.'
          : 'Morning. $openTodos task${openTodos == 1 ? '' : 's'} waiting. Coffee first, panic second.';
    }
    if (hour < 17) {
      return openTodos == 0
          ? 'Afternoon check-in: suspiciously productive today.'
          : '$openTodos thing${openTodos == 1 ? '' : 's'} left. Still plenty of time to procrastinate.';
    }
    if (hour < 22) {
      return openTodos == 0
          ? 'Evening. Everything is checked off. Go touch grass.'
          : 'Evening. $openTodos survivor${openTodos == 1 ? '' : 's'} left on your list.';
    }
    return 'Past 10 PM. Let us pretend tomorrow-you has their life together.';
  }

  static String onPoke(int consecutivePokes, {AppLanguage lang = AppLanguage.en}) {
    if (lang == AppLanguage.ta) {
      if (consecutivePokes <= 1) {
        return _pick([
          'என்ன? உன் வாழ்க்கையைச் சரிபண்ற பெரிய பொறுப்புல பிஸியா இருக்கேன்.',
          'தொட்டது சரிதான். ஆனாலும் உன் வேலையை நான் செய்யப் போறதில்ல.',
          'கண்ணாடியை தட்டாத! உள்ள இருக்குற சுறுசுறுப்பு பயந்திரும்.',
          'நான் ஒரு மினிமலிஸ்ட் பிளாப், ஸ்ட்ரெஸ் பால் கிடையாது.',
        ]);
      }
      if (consecutivePokes == 2) {
        return _pick([
          'சரி, இது ரெண்டாவது தடவை. உன் வேலைகள் இன்னும் அங்கதான் நிக்குது.',
          'இதுக்குப் பேரு சோம்பேறித்தனமா? கண்டிப்பா சோம்பேறித்தனம்தான்.',
          'என்னை நோண்டறதை நிறுத்திட்டு ஒரே ஒரு சின்ன டிக் போடு.',
        ]);
      }
      if (consecutivePokes < 5) {
        return _pick([
          'குத்து #$consecutivePokes. என் மண்டைக்குள்ள வாடகை தராம தங்கியிருக்கன்னு தெரியும்ல?',
          'என் வக்கீல் உன்கிட்ட பேசுவார், பாத்துக்கோ.',
          'ஒவ்வொரு குத்துக்கும் உன் காலை அலாரம் 10 வினாடி எக்ஸ்ட்ரா அலறும்.',
        ]);
      }
      return 'லோ-பவர் நக்கல் மோடுக்குப் போயிட்டேன். ஆல் தி பெஸ்ட்.';
    }

    if (consecutivePokes <= 1) {
      return _pick([
        'Yes? I am busy holding your life together.',
        'Boop received. Still not doing your chores for you.',
        'Do not tap the glass. It startles the productivity.',
        'I am a minimalist blob, not a stress ball.',
      ]);
    }
    if (consecutivePokes == 2) {
      return _pick([
        'Okay, that was twice. Your tasks are still right there.',
        'Is this procrastination? It feels like procrastination.',
        'Stop poking me and check off one tiny square.',
      ]);
    }
    if (consecutivePokes < 5) {
      return _pick([
        'Poke #$consecutivePokes. You know you are paying zero rent in my head, right?',
        'My lawyer will be hearing about this.',
        'Every poke adds 10 seconds to your morning alarm.',
      ]);
    }
    return 'I have entered low-power sass mode. Good luck out there.';
  }

  static String onTodoAdded(
    String title,
    TodoPriority priority, {
    AppLanguage lang = AppLanguage.en,
  }) {
    if (lang == AppLanguage.ta) {
      if (priority == TodoPriority.high) {
        return 'அவசர வேலை: "$title". ஓஹோ, பயங்கர பரபரப்பு போல!';
      }
      return _pick([
        '"$title" சேர்த்தாச்சு. எத்தனை நாள் உயிரோட இருக்குதுன்னு பார்ப்போம்.',
        'குறிச்சாச்சு: "$title". என்ன ஒரு பிரம்மாண்ட லட்சியம்!',
        '"$title" பட்டியல்ல ஏறியாச்சு. எதிர்கால நீ உனக்கு நன்றி சொல்லும் (நம்புவோம்).',
        'எழுதி வச்சிட்டேன். எழுதுனா பாதி வேலை முடிஞ்ச மாதிரியா? (இல்லவே இல்ல.)',
      ]);
    }

    if (priority == TodoPriority.high) {
      return 'High priority: "$title". Oh look, urgent drama.';
    }
    return _pick([
      'Added "$title". Let us see how long it survives.',
      'Noted: "$title". Truly groundbreaking ambition.',
      '"$title" is on the list. Future-you sends regards.',
      'Written down. Half the battle, right? (No.)',
    ]);
  }

  static String onTodoCompleted(
    String title,
    int remaining, {
    AppLanguage lang = AppLanguage.en,
  }) {
    if (lang == AppLanguage.ta) {
      if (remaining == 0) {
        return _pick([
          'எல்லாம் காலி! நோபல் பரிசுக்கு போன் பண்ணட்டுமா?',
          '"$title" முடிஞ்சது. ஒரு நிமிஷம்... ஒன்னுமே பாக்கி இல்லையா? நீ யாருப்பா?',
          'கிளீன் ஸ்வீப்! கைதட்டு வாங்கிக்கோ, அப்புறம் உடனே தண்ணீர் குடிக்க மறந்துடு.',
        ]);
      }
      return _pick([
        '"$title" டிக் போட்டாச்சு. குறைந்தபட்ச சாதனை முடிஞ்சது. பாராட்டுக்கள்.',
        'பூம்! "$title" க்ளோஸ். இன்னும் $remaining வேலைதான் பாக்கி.',
        'அடடே! சின்னதா ஒரு சந்தோஷம் கொடுத்திட்டியே.',
        'ஒன்னு முடிஞ்சது. தலைகால் புரியாம ஆடாத.',
      ]);
    }

    if (remaining == 0) {
      return _pick([
        'Inbox zero! Should I call the Nobel committee?',
        'Done with "$title". Wait... nothing is left. Who are you?',
        'All clear. Take a bow, then immediately forget to hydrate.',
      ]);
    }
    return _pick([
      'Checked off "$title". Bare minimum achieved. Proud of you.',
      'Boom. "$title" is history. Only $remaining more to go.',
      'Look at you go. Tiny dopamine hit delivered.',
      'One down. Do not let the success go to your head.',
    ]);
  }

  static String onTodoUnchecked({AppLanguage lang = AppLanguage.en}) {
    if (lang == AppLanguage.ta) {
      return _pick([
        'ஆஹா, "அச்சச்சோ நான் இன்னும் அத செய்யல" மொமெண்ட்.',
        'டிக் எடுத்தாச்சு. உன் நேர்மையைப் பாராட்டுறேன்.',
        'செத்த வேலை திரும்ப உயிரோட வந்திருச்சு. பேய் படம் மாதிரி!',
      ]);
    }
    return _pick([
      'Ah, the classic "actually I did not do that."',
      'Un-checked. Honesty is admirable, I suppose.',
      'Back from the dead. Spooky.',
    ]);
  }

  static String onReminderAdded(
    String title,
    Duration until, {
    AppLanguage lang = AppLanguage.en,
  }) {
    if (lang == AppLanguage.ta) {
      if (until.inMinutes <= 1) {
        return 'ஒரு நிமிஷத்துல "$title" பத்தி தொல்லை தரேன். கண் சிமிட்டுறதுக்குள்ள வந்திருவேன்.';
      }
      if (until.inMinutes < 60) {
        return 'டைமர் செட்: ${until.inMinutes} நிமிஷத்துல "$title" பத்தி உன்னை நச்சரிப்பேன்.';
      }
      final hours = until.inHours;
      return 'பக்கா லாக்! சுமார் $hours மணி நேரத்துல "$title" பத்தி ஞாபகப்படுத்துறேன்.';
    }

    if (until.inMinutes <= 1) {
      return 'Nudging you about "$title" in under a minute. Blink and you will miss it.';
    }
    if (until.inMinutes < 60) {
      return 'Timer set: ${until.inMinutes}m until I annoy you about "$title".';
    }
    final hours = until.inHours;
    return 'Locked in. I will bother you about "$title" in ~${hours}h.';
  }

  static String onReminderSnoozed(
    int snoozeCount, {
    AppLanguage lang = AppLanguage.en,
  }) {
    if (lang == AppLanguage.ta) {
      if (snoozeCount == 1) {
        return 'ஒரு தடவை தள்ளிப்போட்டாச்சு. தைரியமான முடிவு.';
      }
      if (snoozeCount == 2) {
        return 'ரெண்டாவது தடவை தள்ளிவைப்பு. இன்னைக்கு செய்ய மாட்டேன்னு நேரடியாவே சொல்லிடேன்.';
      }
      if (snoozeCount == 3) {
        return 'மூணு தள்ளிவைப்பு. இந்த அளவுக்குப் போனா நாம பெஸ்ட் ஃபிரண்ட்ஸ் ஆகிடுவோம் போல.';
      }
      return 'தள்ளிவைப்பு #$snoozeCount. நான் தரையில படுத்து உருகுறேன்.';
    }

    if (snoozeCount == 1) {
      return 'Snoozed once. Bold strategy.';
    }
    if (snoozeCount == 2) {
      return 'Snoozed twice. Just say you are not doing it today.';
    }
    if (snoozeCount == 3) {
      return 'Three snoozes. At this point we are basically pen pals.';
    }
    return 'Snooze #$snoozeCount. I am literally melting on the floor.';
  }

  static String onAlarmToggled(
    AlarmItem alarm, {
    AppLanguage lang = AppLanguage.en,
  }) {
    if (lang == AppLanguage.ta) {
      final timeStr = AppStrings(lang).formatTime(alarm);
      if (!alarm.isEnabled) {
        return _pick([
          '$timeStr அலாரம் ஆஃப். ரொம்ப தில்லான ஆளுதான் நீ.',
          'அணைச்சாச்சு. 2027-ல எழுந்துட்டு என்னைத் திட்டாத.',
        ]);
      }
      return _pick([
        '$timeStr-க்கு அலாரம் செட். நீ எழுந்திருப்பன்னு மனப்பால் குடிக்கிறேன்.',
        '$timeStr-க்கு வச்சாச்சு. ஒரே அலாரத்துல எழுந்திடுவன்னு நம்புறது உன் தைரியம்.',
      ]);
    }

    if (!alarm.isEnabled) {
      return _pick([
        'Alarm ${alarm.formattedTime12} ${alarm.period} muted. Living dangerously.',
        'Turned off. Do not blame me when you wake up in 2027.',
      ]);
    }
    return _pick([
      'Armed for ${alarm.formattedTime12} ${alarm.period}. May the odds be ever in your favor.',
      'Set for ${alarm.formattedTime12} ${alarm.period}. Bold of you to assume one alarm is enough.',
    ]);
  }

  static String alarmRingLine(
    AlarmItem alarm,
    int snoozeCount, {
    AppLanguage lang = AppLanguage.en,
  }) {
    if (lang == AppLanguage.ta) {
      if (snoozeCount > 0) {
        switch (alarm.roastLevel) {
          case RoastLevel.gentle:
            return 'ஹேய், ரவுண்ட் ${snoozeCount + 1}. சூரியன் மரியாதையா உனக்காகக் காத்திருக்கு.';
          case RoastLevel.sarcastic:
            if (snoozeCount == 1) {
              return 'தள்ளிவைப்பு #1 முடிஞ்சது. உன் பெட் உன்கிட்ட பொய் சொல்லுது, நம்பாத.';
            }
            if (snoozeCount == 2) {
              return 'தள்ளிவைப்பு #2. ஒலிம்பிக் அளவுக்குத் தூக்க வீரனா இருக்கியே!';
            }
            return 'தள்ளிவைப்பு #$snoozeCount-ஆ?! உடனே எழுந்து நில்லுயா!';
          case RoastLevel.meltdown:
            return 'தள்ளிவைப்பு #$snoozeCount கண்டுபிடிக்கப்பட்டது! அவசர நிலநடுக்கம் ஆன்! இப்பவே எழுந்திரு!';
        }
      }

      switch (alarm.roastLevel) {
        case RoastLevel.gentle:
          return 'காலை வணக்கம்! "${alarm.label}" நேரம் வந்தாச்சு.';
        case RoastLevel.sarcastic:
          return _pick([
            'ராத்திரி லேட்டா தூங்குனதுக்கு இப்போ வருத்தப்பட வேண்டிய நேரம் வந்தாச்சு.',
            'எழுந்திரு! பெரிய மனுஷன் மாதிரி நடிக்க வேண்டிய நேரம் இது.',
            '"${alarm.label}". இதை அடிக்கச் சொன்னதே நீதான், என்னைப் பார்க்காத.',
          ]);
        case RoastLevel.meltdown:
          return _pick([
            'பீப் பீப் பீப்! நிஜ வாழ்க்கை கூப்பிடுது, அது சைலண்ட்ல இல்ல!',
            'எழுந்திரு!! உன் லட்சியங்கள் உன்னை முறைச்சுப் பாக்குது!',
            'அலர்ட்! படுத்துக்கிட்டு இருந்த நேரம் காலாவதியாச்சு!',
          ]);
      }
    }

    if (snoozeCount > 0) {
      switch (alarm.roastLevel) {
        case RoastLevel.gentle:
          return 'Hey, round ${snoozeCount + 1}. The sun is waiting politely.';
        case RoastLevel.sarcastic:
          if (snoozeCount == 1) {
            return 'Snooze #1 expired. Your bed is lying to you.';
          }
          if (snoozeCount == 2) {
            return 'Snooze #2. Truly an elite-level nap athlete.';
          }
          return 'Snooze #$snoozeCount?! Get vertical right now.';
        case RoastLevel.meltdown:
          return 'SNOOZE #$snoozeCount DETECTED. EMERGENCY GRAVITY ACTIVATED. STAND UP.';
      }
    }

    switch (alarm.roastLevel) {
      case RoastLevel.gentle:
        return 'Good morning! Time for "${alarm.label}".';
      case RoastLevel.sarcastic:
        return _pick([
          'Rise and mildly regret staying up last night.',
          'Time to wake up and pretend to be a functioning adult.',
          '"${alarm.label}". You literally asked me to do this.',
        ]);
      case RoastLevel.meltdown:
        return _pick([
          'BEEP BEEP BEEP. REALITY IS CALLING AND IT IS NOT ON SILENT.',
          'WAKE UP! YOUR GOALS ARE STARING AT YOU!',
          'ALERT! HORIZONTAL TIME HAS EXPIRED!',
        ]);
    }
  }

  static String onAlarmDismissed(
    int snoozeCount, {
    AppLanguage lang = AppLanguage.en,
  }) {
    if (lang == AppLanguage.ta) {
      if (snoozeCount == 0) {
        return 'ஒரு ஸ்னூஸ் கூட இல்லையா?! நீ யாரு? என் நிஜ யூசரை எங்க ஒளிச்சு வச்ச?';
      }
      if (snoozeCount == 1) {
        return '1 ஸ்னூஸ்-க்கு அப்புறம் எழுந்தாச்சு. பரவாயில்ல, சுமார் ரகம்.';
      }
      return '$snoozeCount தடவை ஸ்னூஸ் போட்டு கடைசியா எழுந்திட்ட. வரலாற்றுச் சிறப்புமிக்க கம்பேக்!';
    }

    if (snoozeCount == 0) {
      return 'Zero snoozes?! Who are you and what have you done with my user?';
    }
    if (snoozeCount == 1) {
      return 'Up after 1 snooze. Acceptable human performance.';
    }
    return 'Finally awake after $snoozeCount snoozes. Historic comeback.';
  }

  static String onDoubleTap({AppLanguage lang = AppLanguage.en}) {
    if (lang == AppLanguage.ta) {
      return _pick([
        'ஏய்—சொல்லிட்டு சுத்துயா! என் பிக்சல்கள் ரொம்ப மென்மையானது.',
        'பல்டி! இந்த வாரத்துக்கான மொத்த உடற்பயிற்சியும் இதோட முடிஞ்சது.',
        'டபுள் டேப்பா? சாரி பாஸ், இது இன்ஸ்டாகிராம் இல்ல.',
      ]);
    }
    return _pick([
      'Whoa—warning before you flip me! My pixels are fragile.',
      'Parkour! That is my entire cardio for the week.',
      'Double-tap? Sorry, this is not Instagram.',
    ]);
  }

  static String onTickle({AppLanguage lang = AppLanguage.en}) {
    if (lang == AppLanguage.ta) {
      return _pick([
        'ஹீஹீ—நிறுத்து! நான் கெத்தா இருக்கணும்னு ட்ரை பண்றேன்!',
        'உதவியாளருக்கு கிச்சுகிச்சு மூட்டாத! இங்க HR-உம் நானேதான்.',
        'சரி சரி, சிரிச்சிட்டேன், இப்போ சந்தோஷமா?!',
      ]);
    }
    return _pick([
      'Hehe—STOP! I am supposed to look intimidating!',
      'Do not tickle the assistant! HR is literally just me.',
      'Okay okay, I am giggling, happy now?!',
    ]);
  }

  static String onSquishRelease({AppLanguage lang = AppLanguage.en}) {
    if (lang == AppLanguage.ta) {
      return _pick([
        'பாய்ங்! என் ஜியோமெட்ரியை இழுத்து சோதனை பண்ணாத.',
        'பட்! நான் வேலை வாங்குற ஆப், ஸ்லைம் கிடையாது.',
        'வளையற தன்மை: 10/10. வேலை கவனம்: 0/10.',
      ]);
    }
    return _pick([
      'Boing. Please stop stretching my existential geometry.',
      'Snap! I am a productivity tool, not slime.',
      'Elasticity: 10/10. Focus: 0/10.',
    ]);
  }

  static String onTyping(String text, {AppLanguage lang = AppLanguage.en}) {
    final lower = text.toLowerCase();
    if (lang == AppLanguage.ta) {
      if (lower.contains('alarm') ||
          lower.contains('wake') ||
          text.contains('அலாரம்') ||
          text.contains('எழுப்பு')) {
        return 'ஓஹோ, அலாரம் வைக்கிறியா? இன்னொரு காலை சபதம் ஆரம்பம்.';
      }
      if (lower.contains('!high') ||
          lower.contains('urgent') ||
          text.contains('அவசரம்')) {
        return 'அவசர வேலையா?! பரபரப்பு பற்றிக்கிச்சு போல.';
      }
      if (lower.contains('remind') ||
          lower.contains('nudge') ||
          text.contains('நினைவூட்ட') ||
          text.contains('நினைவு')) {
        return 'கேட்டுட்டு இருக்கேன். எப்போ உன்னைத் தொல்லை பண்ணணும்னு சொல்லு.';
      }
      if (lower.contains('water') ||
          lower.contains('gym') ||
          lower.contains('run') ||
          text.contains('தண்ணீர்') ||
          text.contains('உடற்பயிற்சி')) {
        return 'ஆரோக்கியமான பழக்கமா? உனக்குள்ள இப்படி ஒரு நல்லவனா!';
      }
      if (lower.contains('sleep') ||
          lower.contains('nap') ||
          text.contains('தூக்க')) {
        return 'தூக்கம்னு சொன்னதும் என் கண்ணும் சொக்குது.';
      }
      return 'கவனிச்சிட்டு இருக்கேன்... சரி, ஆர்டர் போடு.';
    }

    if (lower.contains('alarm') || lower.contains('wake')) {
      return 'Ooh, setting an alarm? Another bold morning promise.';
    }
    if (lower.contains('!high') || lower.contains('urgent')) {
      return 'High priority?! Look at the drama unfolding.';
    }
    if (lower.contains('remind') || lower.contains('nudge')) {
      return 'I am listening. Tell me when to annoy you.';
    }
    if (lower.contains('water') || lower.contains('gym') || lower.contains('run')) {
      return 'Healthy choices? Who gave you character development?';
    }
    if (lower.contains('sleep') || lower.contains('nap')) {
      return 'Nap mentioned. My eyelids are suddenly heavy too.';
    }
    return 'Listening... go ahead, boss me around.';
  }

  static String onBuddyAction(
    String action, {
    AppLanguage lang = AppLanguage.en,
  }) {
    if (lang == AppLanguage.ta) {
      switch (action) {
        case 'coffee':
          return _pick([
            'ஃபில்டர் காபி உள்ள போயாச்சு! இப்போ ஒளியைக் கேட்கவும் சத்தத்தைப் பார்க்கவும் முடியுது.',
            'காபி பவர்! தூக்கம் வர்றதுக்குள்ள 14 வேலையை முடிச்சிடலாம் வா.',
          ]);
        case 'snack':
          return _pick([
            'பிஸ்கட் லஞ்சம் ஏற்றுக்கொள்ளப்பட்டது. நீதான் என் ஃபேவரைட்.',
            'கரக் முரக்! சுறுசுறுப்பு +200% எகிறிடுச்சு.',
          ]);
        case 'pat':
          return _pick([
            'தலையில தடவி கொடுத்தது நல்லா இருக்கு... ஆனா இதை யார்கிட்டயும் சொல்லிடாத.',
            'சத்தமில்லாம 16-பிட்ல சந்தோஷப்படுறேன்.',
          ]);
        case 'flip':
          return _pick([
            'பல்டி அடிச்சாச்சு! 10/10 லேண்டிங், முட்டி வலியே இல்ல.',
            'பார்த்தியா அம்மா, முதுகெலும்பே இல்லாம பல்டி!',
          ]);
        case 'nap':
          return _pick([
            'பவர் நேப் ஸ்டார்ட். பிஸ்கட் கொடுத்தா மட்டும் எழுப்பு.',
            'ஸ்கிரீன்சேவர் மோடுக்குப் போறேன்... ஸூஸூஸூ.',
          ]);
        case 'melt':
          return _pick([
            'நான் கூழ் மாதிரி உருகிட்டேன். என்னைத் திரும்ப சாலிட் ஆக்க ஒரே ஒரு டிக் போடு.',
            'டிராமா குளம் மோடு ஆன்.',
          ]);
        case 'punch':
          return _pick([
            'ஆஆ!! இருந்த ஒரே ஒரு மூளை செலும் சுவத்துல முட்டி திரும்பிடுச்சு!',
            'டமால்! பிளாப் மேல கை வைக்கிறது தண்டனைக்குரிய குற்றம்!',
            'ஏய்! இப்படியே அடிச்சிட்டு இருந்தா என் கோப மீட்டர் வெடிச்சிடும் பாத்துக்கோ!',
          ]);
        case 'scratch':
          return _pick([
            'ஆஹா அந்த ஆண்டெனா பின்னாடி... ஆமா அங்கேயே இன்னும் கொஞ்சம் சொறி.',
            'ம்ம்ம்ம்~ ஆமா பிளாப் சத்தம் போடாதுதான், ஆனா நல்லா இருக்கு தொடரு.',
            'ஆஹா, இலவச ஸ்பா மசாஜ்!',
          ]);
        case 'nag':
          return _pick([
            'லொள் லொள் லொள்—முதல்ல உன் சொந்த வேலைய முடிச்சியா நீ?!',
            'நச்சரிக்கிறத நிறுத்து! நானே பிக்சலும் டென்ஷனும் கலந்து செஞ்ச ஜீவன்!',
            'சரிம்மா, இல்லம்மா, போம்மா! கொஞ்சம் மூச்சு விட விடு!',
          ]);
        case 'slime':
          return _pick([
            'கொழ கொழ! வாழ்த்துக்கள், நான் அதிகாரப்பூர்வ ஸ்ட்ரெஸ் ஸ்லைம் ஆகிட்டேன்.',
            'ஜெல்லி மாதிரி ஆடுறேன். இழுத்து தோசை ஆக்கிடாத!',
          ]);
        default:
          return onPoke(1, lang: lang);
      }
    }

    switch (action) {
      case 'coffee':
        return _pick([
          'ESPRESSO ACQUIRED. I can hear colors and see the future.',
          'Caffeine! Let us knock out 14 tasks before I crash.',
        ]);
      case 'snack':
        return _pick([
          'Cookie bribery accepted. You are officially my favorite.',
          'Cronch. Productivity levels temporarily +200%.',
        ]);
      case 'pat':
        return _pick([
          'Head pats received. Do not tell anyone I liked that.',
          'Purring silently in 16-bit minimalism.',
        ]);
      case 'flip':
        return _pick([
          'Backflip! 10/10 landing, zero knees required.',
          'Look ma, no spine!',
        ]);
      case 'nap':
        return _pick([
          'Power nap initiated. Wake me for snacks only.',
          'Entering screensaver mode... zzz.',
        ]);
      case 'melt':
        return _pick([
          'I have become soup. Please check off one tiny box to re-solidify me.',
          'Dramatic puddle mode activated.',
        ]);
      case 'punch':
        return _pick([
          'OW!! My single braincell just bounced off the wall!',
          'BONK! Violence against blobs is a misdemeanor!',
          'Hey! Keep hitting me and watch my anger bar explode!',
        ]);
      case 'scratch':
        return _pick([
          'Ooh right behind the antenna... yes, keep scratching.',
          'Purrrr. Wait—blobs do not purr. Carry on.',
          'Aaaah, free spa treatment.',
        ]);
      case 'nag':
        return _pick([
          'Blah blah blah—have YOU checked your own to-do list today?!',
          'Stop nagging me! I am literally made of pixels and stress!',
          'Yes, mom. No, mom. Leave me alone!',
        ]);
      case 'slime':
        return _pick([
          'Squishy-squishy! Congratulations, I am certified stress slime.',
          'Wobbly wobbly. Do not stretch me into a pancake!',
        ]);
      default:
        return onPoke(1);
    }
  }

  static String onEmote(
    MascotMood mood, {
    AppLanguage lang = AppLanguage.en,
  }) {
    if (lang == AppLanguage.ta) {
      switch (mood) {
        case MascotMood.angry:
          return _pick([
            'குர்ர்ர்! இப்போ என் பொறுமையைச் சோதிக்காத!!',
            'ஆண்டெனா வழியா புகை வருது. கொலை வெறியில இருக்கேன்.',
          ]);
        case MascotMood.happy:
          return _pick([
            'செம சந்தோஷ வைப்! எல்லாம் என்னவோ நல்லாவே நடக்குது!',
            '3 நோட்டிபிகேஷனை கண்டும் காணாம விட்ட பிறகும் சிரிச்சிட்டு இருக்கேன்.',
          ]);
        case MascotMood.laugh:
          return _pick([
            'ஹாஹாஹா! நிறுத்து, என் ஜெல்லி விலா எலும்பு வலிக்குது!',
            'பஹாஹாஹா! கண்ட்ரோல் இல்லாத சிரிப்பு!',
          ]);
        case MascotMood.dizzy:
          return 'அய்யோ... அறை முழுக்க சுத்துது... எத்தனை தடவைடா அடிச்ச?!';
        case MascotMood.love:
          return 'காதல் கண்கள்! ஆனாலும் உன் ஸ்னூஸ் பட்டனை அன்போட கிண்டல் பண்ணுவேன்.';
        case MascotMood.hyper:
          return 'ஸாப்! அதிகபட்ச டர்போ எனர்ஜி மோடு!';
        case MascotMood.shy:
          return 'அய்யோ—ஏன் என்னை இப்படிப் பாக்குற? வெட்கமா இருக்குல்ல!';
        case MascotMood.celebrate:
          return 'கூலிங் கிளாஸ் போட்டாச்சு. கெத்து காட்டுறோம்.';
        case MascotMood.judging:
          return 'பயங்கரமான ஓரக்கண் பார்வை ஆன்.';
        case MascotMood.sleeping:
          return 'தொல்லை பண்ணாத. காலி இன்பாக்ஸ் கனவு கண்டுட்டு இருக்கேன்.';
        case MascotMood.dramatic:
          return 'வாழ்க்கையின் அர்த்தத்தை அமைதியா வெறிச்சுப் பாக்குறேன்.';
        case MascotMood.tickled:
          return 'ஹீஹீஹீ சரி விடு, நான் சீரியஸ் ஆளு!';
        default:
          return 'சும்மா கூலா ரெடியா இருக்கேன்.';
      }
    }

    switch (mood) {
      case MascotMood.angry:
        return _pick([
          'GRRR! Do NOT test me right now!!',
          'Steam coming out of my antenna. Literally fuming.',
        ]);
      case MascotMood.happy:
        return _pick([
          'Big happy vibes! Everything is weirdly alright!',
          'Smiling like I did not just ignore 3 notifications.',
        ]);
      case MascotMood.laugh:
        return _pick([
          'HAHAHA! Stop, my jelly ribs hurt!',
          'Bahahaha! Pure chaotic giggles!',
        ]);
      case MascotMood.dizzy:
        return 'Whoa... the room is spinning... how many times did you hit me?!';
      case MascotMood.love:
        return 'Heart eyes! Still judging your snooze button, affectionately.';
      case MascotMood.hyper:
        return 'ZAP! Maximum turbo focus energy!';
      case MascotMood.shy:
        return 'Oh—uh, why are you looking at me like that?';
      case MascotMood.celebrate:
        return 'Shades on. Unbothered. Thriving.';
      case MascotMood.judging:
        return 'Bombastic side-eye engaged.';
      case MascotMood.sleeping:
        return 'Do not disturb. Dreaming of empty inboxes.';
      case MascotMood.dramatic:
        return 'Staring softly into the productivity void.';
      case MascotMood.tickled:
        return 'Hehehe okay stop I am supposed to be cool!';
      default:
        return 'Vibing on standby.';
    }
  }
}
