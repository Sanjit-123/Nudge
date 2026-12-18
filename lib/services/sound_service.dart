import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import '../models/nudge_models.dart';

enum SoundEffect {
  alarmGentle,
  alarmSarcastic,
  alarmMeltdown,
  reminder,
  taskDone,
  boop,
  slime,
  scratch,
  punch,
  nag,
  laugh,
  cookie,
  coffee,
  ice,
  flip,
  snooze,
}

class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  @visibleForTesting
  static bool disableForTest = false;

  bool enabled = true;

  AudioPlayer? _sfxPlayer;
  AudioPlayer? _alarmPlayer;
  final Map<SoundEffect, Uint8List> _cache = {};

  AudioPlayer _getSfxPlayer() => _sfxPlayer ??= AudioPlayer();
  AudioPlayer _getAlarmPlayer() => _alarmPlayer ??= AudioPlayer();

  Uint8List synthesizeBytes(SoundEffect effect) =>
      _cache.putIfAbsent(effect, () => _synthesize(effect));

  Future<void> play(SoundEffect effect, {double volume = 0.7}) async {
    if (!enabled || disableForTest) return;
    try {
      final bytes = synthesizeBytes(effect);
      final player = _getSfxPlayer();
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setVolume(volume.clamp(0.0, 1.0));
      await player.play(BytesSource(bytes, mimeType: 'audio/wav'));
    } catch (_) {
      // Never crash on browser autoplay restrictions or missing audio hardware.
    }
  }

  Future<void> startAlarmLoop(RoastLevel level) async {
    if (!enabled || disableForTest) return;
    final effect = switch (level) {
      RoastLevel.gentle => SoundEffect.alarmGentle,
      RoastLevel.sarcastic => SoundEffect.alarmSarcastic,
      RoastLevel.meltdown => SoundEffect.alarmMeltdown,
    };
    try {
      final bytes = _cache.putIfAbsent(effect, () => _synthesize(effect));
      final player = _getAlarmPlayer();
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(0.9);
      await player.play(BytesSource(bytes, mimeType: 'audio/wav'));
    } catch (_) {}
  }

  Future<void> stopAlarmLoop() async {
    if (disableForTest) return;
    try {
      await _alarmPlayer?.stop();
    } catch (_) {}
  }

  // --- Pure Dart 16-bit PCM WAV Synthesizer (22,050 Hz Mono) ---

  static const int _sampleRate = 22050;

  Uint8List _synthesize(SoundEffect effect) {
    final samples = switch (effect) {
      SoundEffect.alarmGentle => _notes([
          (523.25, 0.22, 0.45, false),
          (659.25, 0.22, 0.45, false),
          (783.99, 0.36, 0.50, false),
          (0.0, 0.40, 0.0, false),
        ]),
      SoundEffect.alarmSarcastic => _notes([
          (880.0, 0.11, 0.55, false),
          (0.0, 0.07, 0.0, false),
          (880.0, 0.11, 0.55, false),
          (0.0, 0.10, 0.0, false),
          (293.66, 0.24, 0.55, true),
          (0.0, 0.42, 0.0, false),
        ]),
      SoundEffect.alarmMeltdown => _notes([
          (932.33, 0.13, 0.65, true),
          (659.25, 0.13, 0.65, true),
          (987.77, 0.13, 0.68, true),
          (659.25, 0.13, 0.65, true),
          (0.0, 0.20, 0.0, false),
        ]),
      SoundEffect.reminder => _notes([
          (783.99, 0.13, 0.50, false),
          (1046.50, 0.26, 0.55, false),
        ]),
      SoundEffect.taskDone => _notes([
          (659.25, 0.08, 0.45, false),
          (783.99, 0.08, 0.48, false),
          (1046.50, 0.18, 0.55, false),
        ]),
      SoundEffect.boop => _sweep(280, 640, 0.13, amp: 0.48),
      SoundEffect.slime => _wobble(230, 0.22, modHz: 18, amp: 0.46),
      SoundEffect.scratch => _wobble(440, 0.14, modHz: 32, amp: 0.30),
      SoundEffect.punch => _punch(0.18),
      SoundEffect.nag => _notes([
          (210.0, 0.11, 0.45, true),
          (0.0, 0.05, 0.0, false),
          (175.0, 0.15, 0.45, true),
        ]),
      SoundEffect.laugh => _notes([
          (523.25, 0.07, 0.42, false),
          (659.25, 0.07, 0.45, false),
          (783.99, 0.07, 0.48, false),
          (1046.50, 0.14, 0.52, false),
        ]),
      SoundEffect.cookie => _notes([
          (420.0, 0.05, 0.45, true),
          (0.0, 0.03, 0.0, false),
          (880.0, 0.12, 0.48, false),
        ]),
      SoundEffect.coffee => _sweep(360, 1220, 0.20, amp: 0.48),
      SoundEffect.ice => _notes([
          (1318.5, 0.09, 0.42, false),
          (1760.0, 0.16, 0.44, false),
        ]),
      SoundEffect.flip => _sweep(320, 820, 0.18, amp: 0.40, mirrorDown: true),
      SoundEffect.snooze => _sweep(460, 210, 0.22, amp: 0.42),
    };
    return _encodeWav(samples);
  }

  List<double> _notes(List<(double freq, double dur, double amp, bool edgy)> spec) {
    final out = <double>[];
    for (final (freq, dur, amp, edgy) in spec) {
      final count = (dur * _sampleRate).round();
      for (var i = 0; i < count; i++) {
        if (freq <= 0) {
          out.add(0.0);
          continue;
        }
        final t = i / _sampleRate;
        final env = _envelope(i, count);
        var wave = math.sin(2 * math.pi * freq * t);
        if (edgy) {
          wave = (wave + 0.45 * math.sin(2 * math.pi * freq * 3 * t)) * 0.72;
        } else {
          wave = (wave + 0.2 * math.sin(2 * math.pi * freq * 2 * t)) * 0.85;
        }
        out.add(wave * amp * env);
      }
    }
    return out;
  }

  List<double> _sweep(
    double f0,
    double f1,
    double dur, {
    double amp = 0.45,
    bool mirrorDown = false,
  }) {
    final count = (dur * _sampleRate).round();
    final out = <double>[];
    var phase = 0.0;
    for (var i = 0; i < count; i++) {
      final p = i / count;
      final u = mirrorDown ? (p < 0.5 ? p * 2 : (1 - p) * 2) : p;
      final freq = f0 + (f1 - f0) * u;
      phase += 2 * math.pi * freq / _sampleRate;
      out.add(math.sin(phase) * amp * _envelope(i, count));
    }
    return out;
  }

  List<double> _wobble(
    double baseFreq,
    double dur, {
    double modHz = 18,
    double amp = 0.42,
  }) {
    final count = (dur * _sampleRate).round();
    final out = <double>[];
    var phase = 0.0;
    for (var i = 0; i < count; i++) {
      final t = i / _sampleRate;
      final freq = baseFreq + math.sin(2 * math.pi * modHz * t) * 55;
      phase += 2 * math.pi * freq / _sampleRate;
      out.add(math.sin(phase) * amp * _envelope(i, count));
    }
    return out;
  }

  List<double> _punch(double dur) {
    final count = (dur * _sampleRate).round();
    final out = <double>[];
    var phase = 0.0;
    final rng = math.Random(42);
    for (var i = 0; i < count; i++) {
      final p = i / count;
      final freq = 220 * math.pow(0.22, p);
      phase += 2 * math.pi * freq / _sampleRate;
      final thud = math.sin(phase) * 0.72;
      final snap = p < 0.14 ? (rng.nextDouble() * 2 - 1) * 0.35 : 0.0;
      out.add((thud + snap) * _envelope(i, count, attackFrac: 0.02));
    }
    return out;
  }

  double _envelope(int i, int total, {double attackFrac = 0.08}) {
    final p = i / total;
    if (p < attackFrac) return p / attackFrac;
    return (1.0 - (p - attackFrac) / (1.0 - attackFrac)).clamp(0.0, 1.0);
  }

  Uint8List _encodeWav(List<double> samples) {
    final dataBytes = samples.length * 2;
    final bd = ByteData(44 + dataBytes);

    void writeStr(int offset, String s) {
      for (var i = 0; i < s.length; i++) {
        bd.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    writeStr(0, 'RIFF');
    bd.setUint32(4, 36 + dataBytes, Endian.little);
    writeStr(8, 'WAVE');
    writeStr(12, 'fmt ');
    bd.setUint32(16, 16, Endian.little);
    bd.setUint16(20, 1, Endian.little); // PCM
    bd.setUint16(22, 1, Endian.little); // Mono
    bd.setUint32(24, _sampleRate, Endian.little);
    bd.setUint32(28, _sampleRate * 2, Endian.little);
    bd.setUint16(32, 2, Endian.little);
    bd.setUint16(34, 16, Endian.little);
    writeStr(36, 'data');
    bd.setUint32(40, dataBytes, Endian.little);

    for (var i = 0; i < samples.length; i++) {
      final v = (samples[i].clamp(-1.0, 1.0) * 32767).round();
      bd.setInt16(44 + i * 2, v, Endian.little);
    }
    return bd.buffer.asUint8List();
  }
}
