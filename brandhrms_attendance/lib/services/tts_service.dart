import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  static final TtsService instance = TtsService._internal();
  TtsService._internal();

  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;
  bool _isMuted = false;
  bool _isInitialized = false;
  String? _lastLocale;
  VoidCallback? onSpeechCompleted;

  bool get isSpeaking => _isSpeaking;
  bool get isMuted => _isMuted;

  void toggleMute() {
    _isMuted = !_isMuted;
    if (_isMuted) {
      stop();
    }
  }

  void setMuted(bool muted) {
    _isMuted = muted;
    if (_isMuted) {
      stop();
    }
  }

  Future<void> init() async {
    if (_isInitialized) return;
    try {
      await _flutterTts.setSpeechRate(0.5); // Natural conversational cadence
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);

      _flutterTts.setStartHandler(() {
        _isSpeaking = true;
      });

      _flutterTts.setCompletionHandler(() {
        _isSpeaking = false;
        onSpeechCompleted?.call();
      });

      _flutterTts.setCancelHandler(() {
        _isSpeaking = false;
      });

      _flutterTts.setErrorHandler((msg) {
        _isSpeaking = false;
        debugPrint('[TTS ERROR] $msg');
        onSpeechCompleted?.call();
      });

      _isInitialized = true;
    } catch (e) {
      debugPrint('[TTS INIT ERROR] $e');
    }
  }

  Future<void> speak(String text, {String? languageCode}) async {
    if (_isMuted || text.trim().isEmpty) return;

    await init();
    try {
      final cleanText = _sanitizeForSpeech(text);
      if (cleanText.isEmpty) return;

      final locale = _mapLocale(languageCode);
      if (_lastLocale != locale) {
        await _flutterTts.setLanguage(locale);
        _lastLocale = locale;
      }

      // Stop active speech only if currently speaking
      if (_isSpeaking) {
        await _flutterTts.stop();
      }
      _isSpeaking = true;
      await _flutterTts.speak(cleanText);
    } catch (e) {
      _isSpeaking = false;
      debugPrint('[TTS SPEAK ERROR] $e');
      onSpeechCompleted?.call();
    }
  }

  Future<void> stop() async {
    try {
      _isSpeaking = false;
      await _flutterTts.stop();
    } catch (_) {}
  }

  String _mapLocale(String? code) {
    switch (code?.toLowerCase()) {
      case 'de':
        return 'de-DE';
      case 'ta':
        return 'ta-IN';
      case 'be':
        return 'ru-RU'; // Fallback to Russian on engines where Belarusian voice is mapped under Slavic
      case 'en':
      default:
        return 'en-US';
    }
  }

  String _sanitizeForSpeech(String raw) {
    // Strip emojis
    var s = raw.replaceAll(
      RegExp(r'[\u{1F300}-\u{1F9FF}\u{2600}-\u{26FF}\u{2700}-\u{27BF}]', unicode: true),
      '',
    );
    // Strip markdown formatting and special icons
    s = s.replaceAll(RegExp(r'\*\*|\*|#+|`'), '');
    s = s.replaceAll(RegExp(r'^[•\-\*]\s+', multiLine: true), '');
    s = s.replaceAll(RegExp(r'[⚠️📋✅🎉👋🚫✓→•]'), '');
    // Collapse multiple whitespace
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    return s;
  }
}
