import 'package:flutter_tts/flutter_tts.dart';

class TTSService {
  static final TTSService _instance = TTSService._internal();
  factory TTSService() => _instance;
  TTSService._internal();

  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;
  bool _isSpeaking = false;
  String _currentLanguage = 'en'; // Default language

  // Supported languages with their locale IDs
  static const Map<String, String> supportedLanguages = {
    'en': 'en-US',
    'ar': 'ar-SA', // Arabic (Saudi Arabia)
  };

  // Language-specific settings
  static const Map<String, Map<String, dynamic>> languageSettings = {
    'en': {
      'speechRate': 0.5,
      'pitch': 1.0,
      'volume': 1.0,
    },
    'ar': {
      'speechRate': 0.4, // Slightly slower for Arabic
      'pitch': 1.0,
      'volume': 1.0,
    },
  };

  /// Initialize text-to-speech service
  Future<bool> initialize() async {
    if (_isInitialized) return true;
    
    try {
      // Set initial language
      await setLanguage(_currentLanguage);
      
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

  /// Set the language for text-to-speech
  Future<bool> setLanguage(String languageCode) async {
    if (!supportedLanguages.containsKey(languageCode)) {
      print('TTS Service: Unsupported language: $languageCode');
      return false;
    }

    try {
      _currentLanguage = languageCode;
      final localeId = supportedLanguages[languageCode]!;
      
      // Set language
      await _flutterTts.setLanguage(localeId);
      
      // Apply language-specific settings
      final settings = languageSettings[languageCode]!;
      await _flutterTts.setSpeechRate(settings['speechRate']);
      await _flutterTts.setPitch(settings['pitch']);
      await _flutterTts.setVolume(settings['volume']);
      
      // Try to set a voice for the language
      await _setVoiceForLanguage(localeId);
      
      print('TTS Service: Language set to $_currentLanguage ($localeId)');
      return true;
    } catch (e) {
      print('TTS Service set language error: $e');
      return false;
    }
  }

  /// Set appropriate voice for the selected language
  Future<void> _setVoiceForLanguage(String localeId) async {
    try {
      final voices = await _flutterTts.getVoices;
      if (voices != null) {
        // Find a voice that matches the language
        for (var voice in voices) {
          if (voice['locale'] == localeId) {
            await _flutterTts.setVoice(voice);
            print('TTS Service: Voice set for $localeId');
            return;
          }
        }
        // If no exact match, try to find a voice with similar language code
        final languageCode = localeId.split('-')[0];
        for (var voice in voices) {
          if (voice['locale'] != null && 
              voice['locale'].toString().startsWith(languageCode)) {
            await _flutterTts.setVoice(voice);
            print('TTS Service: Similar voice set for $localeId');
            return;
          }
        }
      }
      print('TTS Service: No specific voice found for $localeId, using default');
    } catch (e) {
      print('TTS Service set voice error: $e');
    }
  }

  /// Get current language
  String get currentLanguage => _currentLanguage;

  /// Get supported languages
  Map<String, String> get supportedLanguagesList => Map.from(supportedLanguages);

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
      print('TTS Service speaking in $_currentLanguage: "$text"');
      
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