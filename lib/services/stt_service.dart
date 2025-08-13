import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

class STTService {
  static final STTService _instance = STTService._internal();
  factory STTService() => _instance;
  STTService._internal();

  final SpeechToText _speechToText = SpeechToText();
  bool _isInitialized = false;
  bool _isListening = false;
  String _currentLanguage = 'en'; // Default language

  // Supported languages with their locale IDs
  static const Map<String, String> supportedLanguages = {
    'en': 'en_US',
    'ar': 'ar_SA', // Arabic (Saudi Arabia)
  };

  /// Initialize speech recognition
  Future<bool> initialize() async {
    if (_isInitialized) return true;
    
    try {
      _isInitialized = await _speechToText.initialize(
        onError: (error) {
          print('STT Error: ${error.errorMsg}');
        },
        onStatus: (status) {
          print('STT Status: $status');
        },
      );
      
      if (_isInitialized) {
        print('STT Service initialized successfully');
        // Set initial language
        await setLanguage(_currentLanguage);
      } else {
        print('STT Service failed to initialize');
      }
      
      return _isInitialized;
    } catch (e) {
      print('STT Service initialization error: $e');
      return false;
    }
  }

  /// Set the language for speech recognition
  Future<bool> setLanguage(String languageCode) async {
    if (!supportedLanguages.containsKey(languageCode)) {
      print('STT Service: Unsupported language: $languageCode');
      return false;
    }

    try {
      _currentLanguage = languageCode;
      final localeId = supportedLanguages[languageCode]!;
      
      // Check if the language is available on the device
      final availableLocales = await _speechToText.locales();
      final isAvailable = availableLocales.any((locale) => locale.localeId == localeId);
      
      if (!isAvailable) {
        print('STT Service: Language $localeId not available on device, using default');
        // Fallback to default language if the requested language is not available
        _currentLanguage = 'en';
      }
      
      print('STT Service: Language set to $_currentLanguage (${supportedLanguages[_currentLanguage]})');
      return true;
    } catch (e) {
      print('STT Service set language error: $e');
      return false;
    }
  }

  /// Get current language
  String get currentLanguage => _currentLanguage;

  /// Get supported languages
  Map<String, String> get supportedLanguagesList => Map.from(supportedLanguages);

  /// Start listening for speech input
  Future<bool> startListening({
    required Function(String text) onPartialResult,
    required Function(String text) onFinalResult,
    required Function(String error) onError,
  }) async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) {
        onError('Speech recognition not initialized');
        return false;
      }
    }

    if (_isListening) {
      print('STT Service already listening');
      return false;
    }

    try {
      final localeId = supportedLanguages[_currentLanguage]!;
      
      await _speechToText.listen(
        onResult: (SpeechRecognitionResult result) {
          if (result.finalResult) {
            print('STT Final result (${_currentLanguage}): ${result.recognizedWords}');
            onFinalResult(result.recognizedWords);
          } else {
            print('STT Partial result (${_currentLanguage}): ${result.recognizedWords}');
            onPartialResult(result.recognizedWords);
          }
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        localeId: localeId,
      );
      
      _isListening = true;

      if (_isListening) {
        print('STT Service started listening in $_currentLanguage');
      } else {
        onError('Failed to start listening');
      }

      return _isListening;
    } catch (e) {
      print('STT Service start listening error: $e');
      onError('Error starting speech recognition: $e');
      return false;
    }
  }

  /// Stop listening for speech input
  Future<void> stopListening() async {
    if (!_isListening) {
      print('STT Service not listening');
      return;
    }

    try {
      await _speechToText.stop();
      _isListening = false;
      print('STT Service stopped listening');
    } catch (e) {
      print('STT Service stop listening error: $e');
    }
  }

  /// Check if currently listening
  bool get isListening => _isListening;

  /// Check if service is initialized
  bool get isInitialized => _isInitialized;

  /// Cancel current listening session
  Future<void> cancel() async {
    if (_isListening) {
      try {
        await _speechToText.cancel();
        _isListening = false;
        print('STT Service cancelled');
      } catch (e) {
        print('STT Service cancel error: $e');
      }
    }
  }
} 