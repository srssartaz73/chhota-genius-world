import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../models/question.dart';

/// Chiku's voice (offline Android TTS, en-IN + hi-IN) and the bundled
/// cartoon sound effects.
///
/// Silent-voice fixes baked in:
///  * AndroidManifest declares the TTS_SERVICE `queries` intent (Android 11+
///    hides TTS engines from apps without it — the #1 cause of silent TTS).
///  * Google's speech engine is selected explicitly when installed.
///  * Volume 1.0, awaitSpeakCompletion, flush queue on every new line.
///  * Sound effects use a "mix with others" audio focus so they never cut
///    Chiku's voice off.
///  * Language fallbacks: hi-IN → hi_IN → hi, en-IN → en_IN → en-GB → en-US.
class AudioTts {
  AudioTts._();
  static final AudioTts I = AudioTts._();

  final FlutterTts _tts = FlutterTts();
  final Map<String, AudioPlayer> _sfx = {};
  String? _enLang;
  String? _hiLang;
  String? _activeLang;
  int _token = 0;
  bool ready = false;

  /// Notifies the mascot so it can animate its mouth while talking.
  final ValueNotifier<bool> speaking = ValueNotifier(false);

  static const sounds = ['pop', 'sparkle', 'boing', 'giggle', 'applause', 'tap', 'whoosh', 'yawn'];

  Future<void> init() async {
    try {
      final engines = (await _tts.getEngines as List?)?.cast<Object?>() ?? const [];
      if (engines.contains('com.google.android.tts')) {
        await _tts.setEngine('com.google.android.tts');
      }
    } catch (_) {}
    await _tts.awaitSpeakCompletion(true);
    await _tts.setVolume(1.0);
    await _tts.setSpeechRate(0.42); // slow & clear for 3–6 year olds
    await _tts.setPitch(1.25); // friendly baby-elephant pitch
    try {
      await _tts.setQueueMode(0); // flush
    } catch (_) {}

    _enLang = await _firstAvailable(['en-IN', 'en_IN', 'en-GB', 'en-US', 'en']);
    _hiLang = await _firstAvailable(['hi-IN', 'hi_IN', 'hi']);

    _tts.setStartHandler(() => speaking.value = true);
    _tts.setCompletionHandler(() => speaking.value = false);
    _tts.setCancelHandler(() => speaking.value = false);
    _tts.setErrorHandler((_) => speaking.value = false);

    try {
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
      );
    } catch (_) {}
    for (final s in sounds) {
      final p = AudioPlayer(playerId: 'sfx_$s');
      try {
        await p.setReleaseMode(ReleaseMode.stop);
        await p.setVolume(0.9);
        await p.setSource(AssetSource('audio/$s.wav'));
      } catch (_) {}
      _sfx[s] = p;
    }
    ready = true;
  }

  Future<String?> _firstAvailable(List<String> langs) async {
    for (final l in langs) {
      try {
        final ok = await _tts.isLanguageAvailable(l);
        if (ok == true || ok == 1) return l;
      } catch (_) {}
    }
    return langs.first;
  }

  Future<void> _use(Lang lang) async {
    final target = lang == Lang.hi ? (_hiLang ?? 'hi-IN') : (_enLang ?? 'en-IN');
    if (_activeLang != target) {
      await _tts.setLanguage(target);
      _activeLang = target;
    }
  }

  /// Speaks the segments one after another. A newer call interrupts.
  Future<void> say(List<Say> parts) async {
    final my = ++_token;
    try {
      await _tts.stop();
    } catch (_) {}
    for (final part in parts) {
      if (my != _token) return;
      final text = part.text.trim();
      if (text.isEmpty) continue;
      try {
        await _use(part.lang);
        if (my != _token) return;
        await _tts.speak(text);
      } catch (e) {
        debugPrint('TTS error: $e');
      }
    }
    if (my == _token) speaking.value = false;
  }

  Future<void> stopVoice() async {
    _token++;
    speaking.value = false;
    try {
      await _tts.stop();
    } catch (_) {}
  }

  Future<void> sfx(String name) async {
    final p = _sfx[name];
    if (p == null) return;
    try {
      await p.stop();
      await p.resume();
    } catch (_) {
      try {
        await p.play(AssetSource('audio/$name.wav'));
      } catch (_) {}
    }
  }
}
