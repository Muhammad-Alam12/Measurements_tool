import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'settings_service.dart';

enum Sfx { tick, cardinal, beep, alert }

/// Plays the bundled short WAV cues and haptics, honouring user settings.
class FeedbackService extends GetxService {
  FeedbackService(this._settings);

  final SettingsService _settings;
  final Map<Sfx, AudioPool> _pools = {};

  static const _files = {
    Sfx.tick: 'sounds/tick.wav',
    Sfx.cardinal: 'sounds/cardinal.wav',
    Sfx.beep: 'sounds/beep.wav',
    Sfx.alert: 'sounds/alert.wav',
  };

  /// Returns at once; sounds load in the background so a slow or stuck
  /// audio plugin can never stop the app from opening.
  Future<FeedbackService> init() async {
    _loadSounds();
    return this;
  }

  Future<void> _loadSounds() async {
    for (final entry in _files.entries) {
      try {
        _pools[entry.key] = await AudioPool.createFromAsset(
          path: entry.value,
          maxPlayers: entry.key == Sfx.tick ? 4 : 2,
          playerMode: PlayerMode.lowLatency,
        ).timeout(const Duration(seconds: 5));
      } catch (e) {
        debugPrint('FeedbackService: could not load ${entry.value}: $e');
      }
    }
  }

  Future<void> play(Sfx sfx, {bool force = false}) async {
    if (!force && !_settings.sound.value) return;
    try {
      await _pools[sfx]?.start(volume: sfx == Sfx.tick ? 0.6 : 1.0);
    } catch (_) {
      // Audio is a nice-to-have; never crash a measurement because of it.
    }
  }

  void selection() {
    if (_settings.haptics.value) HapticFeedback.selectionClick();
  }

  void light() {
    if (_settings.haptics.value) HapticFeedback.lightImpact();
  }

  void medium() {
    if (_settings.haptics.value) HapticFeedback.mediumImpact();
  }

  void heavy() {
    if (_settings.haptics.value) HapticFeedback.heavyImpact();
  }

  @override
  void onClose() {
    for (final p in _pools.values) {
      p.dispose();
    }
    super.onClose();
  }
}
