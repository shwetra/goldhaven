import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';

class AudioService extends ChangeNotifier {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _clickPlayer = AudioPlayer();
  final AudioPlayer _musicPlayer = AudioPlayer();
  
  bool _soundEnabled = true;
  bool _musicEnabled = true;
  bool _isMusicPlaying = false;

  bool get soundEnabled => _soundEnabled;
  bool get musicEnabled => _musicEnabled;
  bool get isMusicPlaying => _isMusicPlaying;

  static Future<void> init() async {
    await _instance._clickPlayer.setReleaseMode(ReleaseMode.release);
    await _instance._musicPlayer.setReleaseMode(ReleaseMode.loop);
  }

  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
    notifyListeners();
  }

  void setMusicEnabled(bool enabled) {
    _musicEnabled = enabled;
    if (enabled) {
      playMusic();
    } else {
      stopMusic();
    }
    notifyListeners();
  }

  Future<void> playClickSound() async {
    if (!_soundEnabled) return;
    try {
      await _clickPlayer.play(AssetSource('sound/button-394464.mp3'));
    } catch (e) {
      debugPrint('Error playing click sound: $e');
    }
  }

  Future<void> playMusic() async {
    if (!_musicEnabled || _isMusicPlaying) return;
    try {
      await _musicPlayer.play(AssetSource('sound/meet-me-at-the-plaza-176853.mp3'), volume: 0.4);
      _isMusicPlaying = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error playing music: $e');
    }
  }

  Future<void> stopMusic() async {
    try {
      await _musicPlayer.stop();
      _isMusicPlaying = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error stopping music: $e');
    }
  }

  @override
  void dispose() {
    _clickPlayer.dispose();
    _musicPlayer.dispose();
    super.dispose();
  }
}
