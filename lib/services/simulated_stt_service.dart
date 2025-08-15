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
  
  // Demo phrases for different languages - More realistic and varied
  static const Map<String, List<String>> _demoPhrases = {
    'en': [
      'Hello, how are you today?',
      'Good morning everyone, welcome to our meeting',
      'Thank you very much for your help',
      'Have a wonderful and productive day ahead',
      'What is your name and where are you from?',
      'I absolutely love learning sign language',
      'Please help me understand this better',
      'Goodbye for now, see you again soon',
      'How is the weather looking today?',
      'Nice to meet you, pleasure to make your acquaintance',
      'Could you please repeat that slowly?',
      'I am very excited about this project',
      'The weather is absolutely beautiful today',
      'Thank you for taking the time to help me',
      'Have you had your lunch yet today?',
    ],
    'ar': [
      'مرحبا، كيف حالك اليوم؟',
      'صباح الخير للجميع، أهلا وسهلا بكم في اجتماعنا',
      'شكرا جزيلا لك على مساعدتك',
      'أتمنى لك يوما رائعا ومثمرا',
      'ما اسمك ومن أين أنت؟',
      'أحب تعلم لغة الإشارة كثيرا',
      'من فضلك ساعدني على فهم هذا بشكل أفضل',
      'وداعا الآن، أراك مرة أخرى قريبا',
      'كيف يبدو الطقس اليوم؟',
      'تشرفت بمقابلتك، سررت بلقائك',
      'هل يمكنك تكرار ذلك ببطء من فضلك؟',
      'أنا متحمس جدا لهذا المشروع',
      'الطقس جميل جدا اليوم',
      'شكرا لك على أخذ الوقت لمساعدتي',
      'هل تناولت وجبة الغداء اليوم؟',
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
    
    // Use natural speech patterns for more realistic simulation
    if (Random().nextBool()) {
      _simulateNaturalSpeechPatterns();
    } else {
      _simulateRealisticSpeechRecognition();
    }
    
    return true;
  }
  
  /// Simulate realistic human speech recognition
  void _simulateRealisticSpeechRecognition() {
    final phrase = _getRandomPhrase();
    final words = phrase.split(' ');
    
    print('🎤 Simulating realistic speech: "$phrase"');
    
    // Start with empty partial result
    onPartialResult?.call('');
    
    // Simulate gradual word recognition with realistic timing
    int currentWordIndex = 0;
    
    Timer.periodic(const Duration(milliseconds: 800), (timer) {
      if (!_isListening || currentWordIndex >= words.length) {
        timer.cancel();
        
        if (_isListening) {
          // Complete the phrase
          final finalText = words.join(' ');
          print('✅ Final recognition: "$finalText"');
          onFinalResult?.call(finalText);
          _stopListening();
        }
        return;
      }
      
      // Add next word to partial result
      final partialWords = words.take(currentWordIndex + 1);
      final partialText = partialWords.join(' ');
      
      print('📝 Partial recognition: "$partialText"');
      onPartialResult?.call(partialText);
      
      currentWordIndex++;
      
      // Add natural pause between words (human-like)
      if (currentWordIndex < words.length) {
        // Pause before next word (simulate thinking/breathing)
        Timer(const Duration(milliseconds: 400), () {
          if (_isListening) {
            // Continue with next word
          }
        });
      }
    });
  }
  
  /// Simulate natural speech patterns with realistic behavior
  void _simulateNaturalSpeechPatterns() {
    final phrase = _getRandomPhrase();
    final words = phrase.split(' ');
    
    print('🎤 Simulating natural speech patterns: "$phrase"');
    
    // Start with empty partial result
    onPartialResult?.call('');
    
    int currentWordIndex = 0;
    bool isThinking = false;
    
    Timer.periodic(const Duration(milliseconds: 1000), (timer) {
      if (!_isListening || currentWordIndex >= words.length) {
        timer.cancel();
        
        if (_isListening) {
          final finalText = words.join(' ');
          print('✅ Final recognition: "$finalText"');
          onFinalResult?.call(finalText);
          _stopListening();
        }
        return;
      }
      
      // Simulate thinking pause occasionally (like humans do)
      if (Random().nextInt(10) < 3 && currentWordIndex > 0) {
        isThinking = true;
        print('🤔 Thinking pause...');
        
        Timer(const Duration(milliseconds: 1200), () {
          if (_isListening) {
            isThinking = false;
            _continueWordRecognition(timer, words, currentWordIndex);
          }
        });
        return;
      }
      
      _continueWordRecognition(timer, words, currentWordIndex);
    });
  }
  
  /// Continue word recognition after thinking pause
  void _continueWordRecognition(Timer timer, List<String> words, int currentWordIndex) {
    if (!_isListening) return;
    
    final partialWords = words.take(currentWordIndex + 1);
    final partialText = partialWords.join(' ');
    
    print('📝 Partial recognition: "$partialText"');
    onPartialResult?.call(partialText);
    
    currentWordIndex++;
    
    // Natural pause between words
    if (currentWordIndex < words.length) {
      Timer(const Duration(milliseconds: 600), () {
        if (_isListening) {
          // Continue with next word
        }
      });
    }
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

  /// Simulate a specific phrase (for demo purposes) - More realistic
  void simulatePhrase(String phrase) {
    if (!_isInitialized) return;
    
    print('🎤 Simulating specific phrase: "$phrase"');
    
    // Simulate partial results with realistic timing
    final words = phrase.split(' ');
    int currentIndex = 0;
    
    // Start with empty partial
    onPartialResult?.call('');
    
    Timer.periodic(const Duration(milliseconds: 1000), (timer) {
      if (currentIndex >= words.length) {
        timer.cancel();
        print('✅ Final recognition: "$phrase"');
        onFinalResult?.call(phrase);
        return;
      }
      
      final partialText = words.take(currentIndex + 1).join(' ');
      print('📝 Partial recognition: "$partialText"');
      onPartialResult?.call(partialText);
      currentIndex++;
      
      // Add natural pause between words
      if (currentIndex < words.length) {
        Timer(const Duration(milliseconds: 600), () {
          // Continue with next word
        });
      }
    });
  }

  /// Dispose resources
  void dispose() {
    _stopListening();
  }
} 