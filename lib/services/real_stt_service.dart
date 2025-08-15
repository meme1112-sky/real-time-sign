import 'package:speech_to_text/speech_to_text.dart' as stt;

/// Real STT Service with Google Meet-style permission handling
class RealSTTService {
  static final RealSTTService _instance = RealSTTService._internal();
  factory RealSTTService() => _instance;
  RealSTTService._internal();

  // STT instance
  final stt.SpeechToText _speech = stt.SpeechToText();
  
  // State management
  bool _isInitialized = false;
  bool _isListening = false;
  String _currentLanguage = 'en';
  
  // Supported languages
  static const Map<String, String> supportedLanguages = {
    'en': 'en_US',
    'ar': 'ar_SA',
  };

  /// Initialize the STT service
  Future<bool> initialize() async {
    try {
      print('🎤 Initializing Real STT Service...');
      
      // Initialize STT
      final available = await _speech.initialize(
        onError: (error) {
          print('❌ STT Error: ${error.errorMsg}');
        },
        onStatus: (status) {
          print('🎤 STT Status: $status');
        },
      );
      
      if (available) {
        _isInitialized = true;
        print('✅ Real STT Service initialized successfully');
        return true;
      } else {
        print('❌ STT not available on this device');
        return false;
      }
    } catch (e) {
      print('❌ STT initialization failed: $e');
      return false;
    }
  }

  /// Set language for STT
  Future<bool> setLanguage(String languageCode) async {
    try {
      if (!_isInitialized) {
        print('❌ STT not initialized');
        return false;
      }
      
      final locale = supportedLanguages[languageCode];
      if (locale == null) {
        print('❌ Unsupported language: $languageCode');
        return false;
      }
      
      _currentLanguage = languageCode;
      print('🌍 STT language set to: $languageCode ($locale)');
      return true;
    } catch (e) {
      print('❌ Failed to set language: $e');
      return false;
    }
  }

  /// Start listening for speech
  Future<bool> startListening({
    required Function(String text) onResult,
    required Function(String text) onFinalResult,
    required Function() onListeningComplete,
  }) async {
    try {
      if (!_isInitialized) {
        print('❌ STT not initialized');
        return false;
      }
      
      if (_isListening) {
        print('⚠️ Already listening');
        return false;
      }
      
      print('🎤 Starting real STT listening...');
      
      final success = await _speech.listen(
        onResult: (result) {
          if (result.finalResult) {
            print('🎤 Final result: ${result.recognizedWords}');
            onFinalResult(result.recognizedWords);
            _isListening = false;
            onListeningComplete();
          } else {
            print('🎤 Partial result: ${result.recognizedWords}');
            onResult(result.recognizedWords);
          }
        },
        localeId: supportedLanguages[_currentLanguage],
        listenMode: stt.ListenMode.confirmation,
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        onSoundLevelChange: (level) {
          // Optional: Handle sound level changes
        },
      );
      
      if (success) {
        _isListening = true;
        print('✅ Real STT listening started');
        return true;
      } else {
        print('❌ Failed to start STT listening');
        return false;
      }
    } catch (e) {
      print('❌ Start listening failed: $e');
      return false;
    }
  }

  /// Stop listening
  Future<bool> stopListening() async {
    try {
      if (!_isListening) {
        print('⚠️ Not currently listening');
        return false;
      }
      
      print('⏹️ Stopping real STT listening...');
      await _speech.stop();
      _isListening = false;
      print('✅ Real STT listening stopped');
      return true;
    } catch (e) {
      print('❌ Stop listening failed: $e');
      return false;
    }
  }

  /// Check if currently listening
  bool get isListening => _isListening;

  /// Check if service is initialized
  bool get isInitialized => _isInitialized;

  /// Get current language
  String get currentLanguage => _currentLanguage;

  /// Get supported languages
  Map<String, String> get supportedLanguagesMap => supportedLanguages;

  /// Dispose resources
  void dispose() {
    try {
      if (_isListening) {
        _speech.stop();
      }
      _isListening = false;
      _isInitialized = false;
      print('🗑️ Real STT Service disposed');
    } catch (e) {
      print('❌ Dispose failed: $e');
    }
  }
} 