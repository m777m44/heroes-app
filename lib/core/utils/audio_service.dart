import 'package:audioplayers/audioplayers.dart';

class AudioService {
  static final AudioPlayer _player = AudioPlayer();
  static bool _initialized = false;
  static bool _muted = false;
  
  static Future<void> init() async {
    if (_initialized) return;
    try {
      await _player.setReleaseMode(ReleaseMode.release);
      _muted = !PrefsService.getSoundEnabled();
      _initialized = true;
    } catch (e) {
      // تجاهل أخطاء تهيئة الصوت
    }
  }
  
  static bool get isMuted => _muted;
  static bool get isInitialized => _initialized;
  
  static Future<void> toggleMute() async {
    _muted = !_muted;
    await PrefsService.setSoundEnabled(!_muted);
  }
  
  static Future<void> setMuted(bool muted) async {
    _muted = muted;
    await PrefsService.setSoundEnabled(!muted);
  }
  
  static Future<void> playTap() async {
    if (_muted || !_initialized) return;
    try {
      await _player.play(AssetSource('sounds/tap.mp3'), volume: 0.5);
    } catch (e) {
      // تجاهل أخطاء التشغيل
    }
  }
  
  static Future<void> playSuccess() async {
    if (_muted || !_initialized) return;
    try {
      await _player.play(AssetSource('sounds/success.mp3'), volume: 0.6);
    } catch (e) {
      // تجاهل أخطاء التشغيل
    }
  }
  
  static Future<void> playError() async {
    if (_muted || !_initialized) return;
    try {
      await _player.play(AssetSource('sounds/error.mp3'), volume: 0.5);
    } catch (e) {
      // تجاهل أخطاء التشغيل
    }
  }
  
  static Future<void> playRefresh() async {
    if (_muted || !_initialized) return;
    try {
      await _player.play(AssetSource('sounds/refresh.mp3'), volume: 0.4);
    } catch (e) {
      // تجاهل أخطاء التشغيل
    }
  }
  
  static Future<void> playLock() async {
    if (_muted || !_initialized) return;
    try {
      await _player.play(AssetSource('sounds/lock.mp3'), volume: 0.5);
    } catch (e) {
      // تجاهل أخطاء التشغيل
    }
  }
  
  static Future<void> playUnlock() async {
    if (_muted || !_initialized) return;
    try {
      await _player.play(AssetSource('sounds/unlock.mp3'), volume: 0.5);
    } catch (e) {
      // تجاهل أخطاء التشغيل
    }
  }
  
  static Future<void> dispose() async {
    await _player.dispose();
    _initialized = false;
  }
}