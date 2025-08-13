import 'dart:async';
import 'dart:math';

class SimulatedSTTService {
  static final SimulatedSTTService _instance = SimulatedSTTService._internal();
  factory SimulatedSTTService() => _instance;
  SimulatedSTTService._internal();

  bool _isInitialized = false;
  bool _isListening = false;
  String _currentLanguage = 'en';
  Timer? _listeningTimer;
  Timer? _recognitionTimer;
  
  // Demo phrases for different languages
  static const Map<String, List<String>> _demoPhrases = {
    'en': [
      'Hello, how are you?',
      'Good morning everyone',
      'Thank you very much',
      'Have a nice day',
      'What is your name?',
      'I love sign language',
      'Please help me',
      'Goodbye, see you later',
      'How is the weather?',
      'Nice to meet you',
    ],
    'ar': [
      'مرحبا، كيف حالك؟',
      'صباح الخير للجميع',
      'شكرا جزيلا لك',
      'أتمنى لك يوما سعيدا',
      'ما اسمك؟',
      'أحب لغة الإشارة',
      'من فضلك ساعدني',
      'وداعا، أراك لاحقا',
      'كيف الطقس؟',
      'تشرفت بمقابلتك',
    ],
  };

  // Callbacks
  Function(String)? onPartialResult;
  Function(String)? onFinalResult;
  Function()? onListeningStarted;
  Function()? onListeningStopped;
  Function(String)? onError;

  /// Initialize the simulated service
  Future<bool> initialize() async {
    await Future.delayed(const Duration(milliseconds: 500)); // Simulate initialization
    _isInitialized = true;
    return true;
  }

  /// Set language for speech recognition
  Future<bool> setLanguage(String languageCode) async {
    if (languageCode == 'en' || languageCode == 'ar') {
      _currentLanguage = languageCode;
      return true;
    }
    return false;
  }

  /// Get current language
  String get currentLanguage => _currentLanguage;

  /// Get supported languages
  List<String> get supportedLanguagesList => ['en', 'ar'];

  /// Start listening (simulated)
  Future<bool> startListening() async {
    if (!_isInitialized || _isListening) return false;
    
    _isListening = true;
    onListeningStarted?.call();
    
    // Simulate listening with partial results
    _listeningTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (!_isListening) {
        timer.cancel();
        return;
      }
      
      // Generate partial results
      final phrase = _getRandomPhrase();
      final partialLength = Random().nextInt(phrase.length) + 1;
      final partialText = phrase.substring(0, partialLength);
      
      onPartialResult?.call(partialText);
    });
    
    // Simulate final recognition after 2-4 seconds
    final recognitionDelay = Duration(milliseconds: 2000 + Random().nextInt(2000));
    _recognitionTimer = Timer(recognitionDelay, () {
      _stopListening();
      final finalPhrase = _getRandomPhrase();
      onFinalResult?.call(finalPhrase);
    });
    
    return true;
  }

  /// Stop listening
  Future<bool> stopListening() async {
    if (!_isListening) return false;
    _stopListening();
    return true;
  }

  /// Stop listening internally
  void _stopListening() {
    _isListening = false;
    _listeningTimer?.cancel();
    _recognitionTimer?.cancel();
    onListeningStopped?.call();
  }

  /// Check if currently listening
  bool get isListening => _isListening;

  /// Check if initialized
  bool get isInitialized => _isInitialized;

  /// Get a random demo phrase for current language
  String _getRandomPhrase() {
    final phrases = _demoPhrases[_currentLanguage] ?? _demoPhrases['en']!;
    return phrases[Random().nextInt(phrases.length)];
  }

  /// Simulate a specific phrase (for demo purposes)
  void simulatePhrase(String phrase) {
    if (!_isInitialized) return;
    
    // Simulate partial results
    final words = phrase.split(' ');
    int currentIndex = 0;
    
    Timer.periodic(const Duration(milliseconds: 300), (timer) {
      if (currentIndex >= words.length) {
        timer.cancel();
        onFinalResult?.call(phrase);
        return;
      }
      
      final partialText = words.take(currentIndex + 1).join(' ');
      onPartialResult?.call(partialText);
      currentIndex++;
    });
  }

  /// Dispose resources
  void dispose() {
    _stopListening();
  }
} 