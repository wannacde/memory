import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

class AudioManager {
  static final AudioPlayer _effectsPlayer = AudioPlayer();
  static final AudioPlayer _musicPlayer = AudioPlayer();
  static bool _soundEnabled = true;
  static bool _musicPlaying = false;
  
  // Volume settings
  static double _masterVolume = 1.0;
  static double _effectsVolume = 1.0;
  static double _musicVolume = 1.0;
  static double _ambientVolume = 1.0;

  static void toggleSound() {
    _soundEnabled = !_soundEnabled;
    if (_soundEnabled) {
      startBackgroundMusic();
    } else {
      pauseBackgroundMusic();
    }
  }

  static bool get isSoundEnabled => _soundEnabled;
  
  // Volume getters
  static double get masterVolume => _masterVolume;
  static double get effectsVolume => _effectsVolume;
  static double get musicVolume => _musicVolume;
  static double get ambientVolume => _ambientVolume;
  
  // Volume setters
  static void setMasterVolume(double volume) {
    _masterVolume = volume.clamp(0.0, 1.0);
    _updateAllVolumes();
  }
  
  static void setEffectsVolume(double volume) {
    _effectsVolume = volume.clamp(0.0, 1.0);
    _effectsPlayer.setVolume(_effectsVolume * _masterVolume);
  }
  
  static void setMusicVolume(double volume) {
    _musicVolume = volume.clamp(0.0, 1.0);
    if (_musicPlaying) {
      _musicPlayer.setVolume(_musicVolume * _masterVolume);
    }
  }
  
  static void setAmbientVolume(double volume) {
    _ambientVolume = volume.clamp(0.0, 1.0);
  }
  
  static void _updateAllVolumes() {
    _effectsPlayer.setVolume(_effectsVolume * _masterVolume);
    if (_musicPlaying) {
      _musicPlayer.setVolume(_musicVolume * _masterVolume);
    }
  }

  static Future<void> playCardFlip() async {
    if (!_soundEnabled) return;
    try {
      await _effectsPlayer.setAsset('assets/sounds/flip.mp3');
      await _effectsPlayer.play();
    } catch (e) {
      HapticFeedback.selectionClick();
    }
  }

  static Future<void> playMatch() async {
    if (!_soundEnabled) return;
    try {
      await _effectsPlayer.setAsset('assets/sounds/match.mp3');
      await _effectsPlayer.play();
    } catch (e) {
      HapticFeedback.mediumImpact();
    }
  }

  static Future<void> playMatchFail() async {
    if (!_soundEnabled) return;
    try {
      await _effectsPlayer.setAsset('assets/sounds/fail.mp3');
      await _effectsPlayer.play();
    } catch (e) {
      HapticFeedback.lightImpact();
    }
  }

  static Future<void> playSkill(String skill) async {
    if (!_soundEnabled) return;
    try {
      await _effectsPlayer.setAsset('assets/sounds/skill.mp3');
      await _effectsPlayer.play();
    } catch (e) {
      HapticFeedback.heavyImpact();
    }
  }

  static Future<void> playVictory() async {
    if (!_soundEnabled) return;
    try {
      await _effectsPlayer.setAsset('assets/sounds/victory.mp3');
      await _effectsPlayer.play();
    } catch (e) {
      HapticFeedback.heavyImpact();
    }
  }

  static Future<void> playLose() async {
    if (!_soundEnabled) return;
    try {
      await _effectsPlayer.setAsset('assets/sounds/lose.mp3');
      await _effectsPlayer.play();
    } catch (e) {
      HapticFeedback.mediumImpact();
    }
  }

  static Future<void> startBackgroundMusic() async {
    if (!_soundEnabled || _musicPlaying) return;
    try {
      await _musicPlayer.setAsset('assets/sounds/background.mp3');
      await _musicPlayer.setLoopMode(LoopMode.one);
      await _musicPlayer.setVolume(_musicVolume * _masterVolume);
      await _musicPlayer.play();
      _musicPlaying = true;
    } catch (e) {
      print('Background music not found: $e');
    }
  }

  static Future<void> stopBackgroundMusic() async {
    try {
      await _musicPlayer.stop();
      _musicPlaying = false;
    } catch (e) {
      print('Error stopping music: $e');
    }
  }

  static Future<void> pauseBackgroundMusic() async {
    try {
      await _musicPlayer.pause();
    } catch (e) {
      print('Error pausing music: $e');
    }
  }

  static Future<void> resumeBackgroundMusic() async {
    if (_soundEnabled) {
      try {
        await _musicPlayer.play();
      } catch (e) {
        print('Error resuming music: $e');
      }
    }
  }

  // Ambient Sounds (simplified)
  static Future<void> startAmbientSounds() async {
    // Simplified - no ambient sounds to avoid complexity
  }

  static Future<void> stopAmbientSounds() async {
    // Simplified - no ambient sounds
  }

  static Future<void> pauseAmbientSounds() async {
    // Simplified - no ambient sounds
  }

  static Future<void> resumeAmbientSounds() async {
    // Simplified - no ambient sounds
  }

  // UI Sounds
  static Future<void> playButtonPress() async {
    if (!_soundEnabled) return;
    HapticFeedback.lightImpact();
  }

  static Future<void> playHover() async {
    if (!_soundEnabled) return;
    HapticFeedback.selectionClick();
  }

  static Future<void> dispose() async {
    await _effectsPlayer.dispose();
    await _musicPlayer.dispose();
  }
}