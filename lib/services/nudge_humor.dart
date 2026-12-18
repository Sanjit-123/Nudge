import 'dart:math';
import '../models/nudge_models.dart';

class NudgeHumor {
  static final _rng = Random();

  static String _pick(List<String> options) =>
      options[_rng.nextInt(options.length)];

  static String greetingForHour(int hour, int openTodos, int overdueCount) {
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

  static String onPoke(int consecutivePokes) {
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

  static String onTodoAdded(String title, TodoPriority priority) {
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

  static String onTodoCompleted(String title, int remaining) {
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

  static String onTodoUnchecked() => _pick([
        'Ah, the classic "actually I did not do that."',
        'Un-checked. Honesty is admirable, I suppose.',
        'Back from the dead. Spooky.',
      ]);

  static String onReminderAdded(String title, Duration until) {
    if (until.inMinutes <= 1) {
      return 'Nudging you about "$title" in under a minute. Blink and you will miss it.';
    }
    if (until.inMinutes < 60) {
      return 'Timer set: ${until.inMinutes}m until I annoy you about "$title".';
    }
    final hours = until.inHours;
    return 'Locked in. I will bother you about "$title" in ~${hours}h.';
  }

  static String onReminderSnoozed(int snoozeCount) {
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

  static String onAlarmToggled(AlarmItem alarm) {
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

  static String alarmRingLine(AlarmItem alarm, int snoozeCount) {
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

  static String onAlarmDismissed(int snoozeCount) {
    if (snoozeCount == 0) {
      return 'Zero snoozes?! Who are you and what have you done with my user?';
    }
    if (snoozeCount == 1) {
      return 'Up after 1 snooze. Acceptable human performance.';
    }
    return 'Finally awake after $snoozeCount snoozes. Historic comeback.';
  }

  static String onDoubleTap() => _pick([
        'Whoa—warning before you flip me! My pixels are fragile.',
        'Parkour! That is my entire cardio for the week.',
        'Double-tap? Sorry, this is not Instagram.',
      ]);

  static String onTickle() => _pick([
        'Hehe—STOP! I am supposed to look intimidating!',
        'Do not tickle the assistant! HR is literally just me.',
        'Okay okay, I am giggling, happy now?!',
      ]);

  static String onSquishRelease() => _pick([
        'Boing. Please stop stretching my existential geometry.',
        'Snap! I am a productivity tool, not slime.',
        'Elasticity: 10/10. Focus: 0/10.',
      ]);

  static String onTyping(String text) {
    final lower = text.toLowerCase();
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

  static String onBuddyAction(String action) {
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

  static String onEmote(MascotMood mood) {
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
