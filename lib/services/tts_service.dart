import 'package:flutter_tts/flutter_tts.dart';

class TTSService {
  static final TTSService _instance = TTSService._internal();
  factory TTSService() => _instance;
  TTSService._internal();

  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;
  bool _isSpeaking = false;

  /// Initialize text-to-speech service
  Future<bool> initialize() async {
    if (_isInitialized) return true;
    
    try {
      // Set language to English
      await _flutterTts.setLanguage('en-US');
      
      // Set speech rate (0.1 to 1.0)
      await _flutterTts.setSpeechRate(0.5);
      
      // Set pitch (0.5 to 2.0)
      await _flutterTts.setPitch(1.0);
      
      // Set volume (0.0 to 1.0)
      await _flutterTts.setVolume(1.0);
      
      // Set completion and error handlers
      _flutterTts.setCompletionHandler(() {
        _isSpeaking = false;
        print('TTS completed');
      });
      
      _flutterTts.setErrorHandler((msg) {
        _isSpeaking = false;
        print('TTS error: $msg');
      });
      
      _isInitialized = true;
      print('TTS Service initialized successfully');
      return true;
    } catch (e) {
      print('TTS Service initialization error: $e');
      _isInitialized = false;
      return false;
    }
  }

  /// Speak the given text
  Future<bool> speak(String text) async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) {
        print('TTS Service not initialized');
        return false;
      }
    }

    if (_isSpeaking) {
      print('TTS Service already speaking');
      return false;
    }

    if (text.isEmpty) {
      print('TTS Service: Empty text provided');
      return false;
    }

    try {
      _isSpeaking = true;
      print('TTS Service speaking: "$text"');
      
      final result = await _flutterTts.speak(text);
      
      if (result == 1) {
        print('TTS Service started speaking successfully');
        return true;
      } else {
        print('TTS Service failed to start speaking');
        _isSpeaking = false;
        return false;
      }
    } catch (e) {
      print('TTS Service speak error: $e');
      _isSpeaking = false;
      return false;
    }
  }

  /// Stop current speech
  Future<void> stop() async {
    if (!_isInitialized) return;
    
    try {
      await _flutterTts.stop();
      _isSpeaking = false;
      print('TTS Service stopped');
    } catch (e) {
      print('TTS Service stop error: $e');
    }
  }

  /// Pause current speech
  Future<void> pause() async {
    if (!_isInitialized) return;
    
    try {
      await _flutterTts.pause();
      print('TTS Service paused');
    } catch (e) {
      print('TTS Service pause error: $e');
    }
  }



  /// Check if currently speaking
  bool get isSpeaking => _isSpeaking;

  /// Check if service is initialized
  bool get isInitialized => _isInitialized;

  /// Get available languages
  Future<List<Map<String, String>>> getLanguages() async {
    if (!_isInitialized) return [];
    
    try {
      final languages = await _flutterTts.getLanguages;
      return languages.cast<Map<String, String>>();
    } catch (e) {
      print('TTS Service get languages error: $e');
      return [];
    }
  }

  /// Get available voices
  Future<List<Map<String, String>>> getVoices() async {
    if (!_isInitialized) return [];
    
    try {
      final voices = await _flutterTts.getVoices;
      return voices.cast<Map<String, String>>();
    } catch (e) {
      print('TTS Service get voices error: $e');
      return [];
    }
  }
} 