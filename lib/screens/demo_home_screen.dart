import 'package:flutter/material.dart';
import '../services/simulated_stt_service.dart';
import '../services/tts_service.dart';
import '../services/sign_mapping.dart';
import '../widgets/advanced_3d_avatar.dart';

class DemoHomeScreen extends StatefulWidget {
  const DemoHomeScreen({super.key, this.forceUpdate = true});
  
  final bool forceUpdate;

  @override
  State<DemoHomeScreen> createState() => _DemoHomeScreenState();
}

class _DemoHomeScreenState extends State<DemoHomeScreen> with TickerProviderStateMixin {
  final SimulatedSTTService _sttService = SimulatedSTTService();
  final TTSService _ttsService = TTSService();
  
  bool _isInitialized = false;
  bool _isListening = false;
  String _currentLanguage = 'en';
  String _partialText = '';
  String _finalText = '';
  String _errorText = '';
  String _currentSign = '';
  String _statusText = 'Initializing...';
  
  late AnimationController _micController;
  late Animation<double> _micScaleAnimation;
  late Animation<double> _micColorAnimation;

  @override
  void initState() {
    super.initState();
    
    print('🎯 DEMO HOME SCREEN IS RUNNING! Using Advanced3DAvatar!');
    
    // Initialize microphone animation
    _micController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _micScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _micController,
      curve: Curves.elasticInOut,
    ));
    
    _micColorAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _micController,
      curve: Curves.easeInOut,
    ));

    // Initialize services
    _initializeServices();
    
    // Set up STT callbacks
    _sttService.onPartialResult = _onPartialResult;
    _sttService.onFinalResult = _onFinalResult;
    _sttService.onListeningStarted = _onListeningStarted;
    _sttService.onListeningStopped = _onListeningStopped;
    _sttService.onError = _onError;
  }

  @override
  void dispose() {
    _micController.dispose();
    _sttService.dispose();
    super.dispose();
  }

  Future<void> _initializeServices() async {
    try {
      setState(() {
        _statusText = _currentLanguage == 'en' ? 'Initializing services...' : 'جاري تهيئة الخدمات...';
      });

      // Initialize simulated STT service
      final sttInitialized = await _sttService.initialize();
      if (!sttInitialized) {
        throw Exception('Failed to initialize speech recognition');
      }

      // Initialize sign mapping service
      final mappingInitialized = await SignMappingService.initialize();
      if (!mappingInitialized) {
        throw Exception('Failed to initialize sign mapping');
      }

      // Initialize TTS service
      final ttsInitialized = await _ttsService.initialize();
      if (!ttsInitialized) {
        throw Exception('Failed to initialize text-to-speech');
      }

      if (mounted) {
        setState(() {
          _isInitialized = true;
          _statusText = _currentLanguage == 'en' ? 'Ready for voice input...' : 'جاهز لإدخال الصوت...';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorText = 'Initialization error: $e';
          _statusText = 'Error initializing services';
        });
      }
    }
  }

  void _onPartialResult(String text) {
    if (mounted) {
      setState(() {
        _partialText = text;
        _statusText = _currentLanguage == 'en' ? 'Listening... Speak now' : 'أستمع... تحدث الآن';
      });
    }
  }

  void _onFinalResult(String text) {
    if (mounted) {
      setState(() {
        _finalText = text;
        _partialText = '';
        _statusText = _currentLanguage == 'en' ? 'Processing...' : 'جاري المعالجة...';
      });
      
      // Process the recognized text
      _processRecognizedText(text);
    }
  }

  void _onListeningStarted() {
    if (mounted) {
      setState(() {
        _isListening = true;
        _statusText = _currentLanguage == 'en' ? 'Listening... Speak now' : 'أستمع... تحدث الآن';
      });
      _micController.repeat(reverse: true);
    }
  }

  void _onListeningStopped() {
    if (mounted) {
      setState(() {
        _isListening = false;
        _statusText = _currentLanguage == 'en' ? 'Stopped listening' : 'توقف الاستماع';
      });
      _micController.stop();
    }
  }

  void _onError(String error) {
    if (mounted) {
      setState(() {
        _errorText = error;
        _statusText = 'Error occurred';
      });
    }
  }

  Future<void> _toggleListening() async {
    if (!_isInitialized) return;

    if (_isListening) {
      await _sttService.stopListening();
    } else {
      await _sttService.startListening();
    }
  }

  Future<void> _switchLanguage() async {
    final newLanguage = _currentLanguage == 'en' ? 'ar' : 'en';
    
    try {
      // Switch language in STT service
      final sttSuccess = await _sttService.setLanguage(newLanguage);
      
      // Switch language in TTS service
      final ttsSuccess = await _ttsService.setLanguage(newLanguage);
      
      if (sttSuccess && ttsSuccess) {
        setState(() {
          _currentLanguage = newLanguage;
          _statusText = newLanguage == 'en' ? 'Ready for voice input...' : 'جاهز لإدخال الصوت...';
        });
        
        // Clear previous text when switching languages
        _partialText = '';
        _finalText = '';
        _currentSign = '';
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              newLanguage == 'en' ? 'Language switched to English' : 'تم تغيير اللغة إلى العربية',
              textAlign: TextAlign.center,
            ),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error switching language: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _processRecognizedText(String text) {
    try {
      if (text.isNotEmpty) {
        final signAsset = SignMappingService.mapTextToSignAsset(text, language: _currentLanguage);
        final signData = SignMappingService.getSignData(text, language: _currentLanguage);
        
        if (mounted) {
          setState(() {
            _currentSign = text;
            if (signData != null) {
              _statusText = 'Playing sign: ${signData[_currentLanguage == 'en' ? 'en' : 'ar']}';
            } else {
              _statusText = _currentLanguage == 'en' ? 'Sign not found' : 'لم يتم العثور على الإشارة';
            }
          });
        }
        
        // Speak the recognized text using TTS
        _ttsService.speak(text);
      }
    } catch (e) {
      print('Error processing recognized text: $e');
    }
  }

  void _clearText() {
    setState(() {
      _partialText = '';
      _finalText = '';
      _errorText = '';
      _currentSign = '';
      _statusText = _isInitialized 
          ? (_currentLanguage == 'en' ? 'Ready for voice input...' : 'جاهز لإدخال الصوت...')
          : (_currentLanguage == 'en' ? 'Initializing...' : 'جاري التهيئة...');
    });
  }

  void _simulateDemoPhrase() {
    if (!_isInitialized) return;
    
    final demoPhrases = _currentLanguage == 'en' 
        ? [
            'Hello, how are you?',
            'Good morning everyone',
            'Thank you very much',
            'Have a nice day',
            'What is your name?',
          ]
        : [
            'مرحبا، كيف حالك؟',
            'صباح الخير للجميع',
            'شكرا جزيلا لك',
            'أتمنى لك يوما سعيدا',
            'ما اسمك؟',
          ];
    
    final randomPhrase = demoPhrases[DateTime.now().millisecond % demoPhrases.length];
    _sttService.simulatePhrase(randomPhrase);
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.shade50,
              Colors.purple.shade50,
              Colors.blue.shade100,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _currentLanguage == 'en' ? 'MVP Sign Language App' : 'تطبيق لغة الإشارة',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        // Demo button
                        Container(
                          margin: const EdgeInsets.only(right: 8),
                          child: ElevatedButton.icon(
                            onPressed: _simulateDemoPhrase,
                            icon: const Icon(Icons.play_arrow, size: 16),
                            label: Text(
                              _currentLanguage == 'en' ? 'Demo' : 'تجربة',
                              style: const TextStyle(fontSize: 12),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                          ),
                        ),
                                                 // Language toggle (simple)
                         Container(
                           decoration: BoxDecoration(
                             color: Colors.white.withOpacity(0.9),
                             borderRadius: BorderRadius.circular(20),
                             boxShadow: [
                               BoxShadow(
                                 color: Colors.black.withOpacity(0.1),
                                 blurRadius: 5,
                                 offset: const Offset(0, 2),
                               ),
                             ],
                           ),
                           child: IconButton(
                             icon: Row(
                               mainAxisSize: MainAxisSize.min,
                               children: [
                                 Icon(
                                   _currentLanguage == 'en' ? Icons.language : Icons.translate,
                                   size: 20,
                                   color: _currentLanguage == 'en' ? Colors.blue.shade700 : Colors.green.shade700,
                                 ),
                                 const SizedBox(width: 6),
                                 Icon(
                                   Icons.swap_horiz,
                                   size: 16,
                                   color: _currentLanguage == 'en' ? Colors.blue.shade700 : Colors.green.shade700,
                                 ),
                               ],
                             ),
                             onPressed: _switchLanguage,
                             tooltip: _currentLanguage == 'en' ? 'Switch to Arabic' : 'التبديل إلى الإنجليزية',
                           ),
                         ),
                        // Clear button
                        IconButton(
                          icon: const Icon(Icons.clear_all),
                          onPressed: _clearText,
                          tooltip: _currentLanguage == 'en' ? 'Clear Text' : 'مسح النص',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Main Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      // Left side - Controls and Status
                      Expanded(
                        flex: 1,
                        child: Column(
                          children: [
                            // Status display
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 5,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _currentLanguage == 'en' ? 'Status' : 'الحالة',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue.shade800,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _statusText,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  if (_errorText.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      _errorText,
                                      style: const TextStyle(
                                        color: Colors.red,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            
                            const SizedBox(height: 16),
                            
                            // Microphone control
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 5,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    _currentLanguage == 'en' ? 'Voice Input' : 'إدخال الصوت',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue.shade800,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  AnimatedBuilder(
                                    animation: _micScaleAnimation,
                                    builder: (context, child) {
                                      return Transform.scale(
                                        scale: _isListening ? _micScaleAnimation.value : 1.0,
                                        child: Container(
                                          width: 80,
                                          height: 80,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: _isListening 
                                                ? Colors.red.shade400
                                                : Colors.blue.shade400,
                                            boxShadow: [
                                              BoxShadow(
                                                color: (_isListening ? Colors.red : Colors.blue).withOpacity(0.3),
                                                blurRadius: 20,
                                                spreadRadius: 5,
                                              ),
                                            ],
                                          ),
                                          child: IconButton(
                                            icon: Icon(
                                              _isListening ? Icons.mic : Icons.mic_none,
                                              size: 40,
                                              color: Colors.white,
                                            ),
                                            onPressed: _toggleListening,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _isListening 
                                        ? (_currentLanguage == 'en' ? 'Tap to stop' : 'اضغط للتوقف')
                                        : (_currentLanguage == 'en' ? 'Tap to start' : 'اضغط للبدء'),
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            const SizedBox(height: 16),
                            
                            // Demo info
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(color: Colors.orange.shade200),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.info, color: Colors.orange.shade700),
                                      const SizedBox(width: 8),
                                      Text(
                                        _currentLanguage == 'en' ? 'Demo Mode' : 'وضع التجربة',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.orange.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _currentLanguage == 'en' 
                                        ? 'This is a simulated speech recognition system for demonstration purposes. No microphone required!'
                                        : 'هذا نظام محاكاة للتعرف على الكلام لأغراض العرض التوضيحي. لا يلزم ميكروفون!',
                                    style: TextStyle(
                                      color: Colors.orange.shade700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(width: 16),
                      
                      // Right side - Avatar and Text Display
                      Expanded(
                        flex: 2,
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              // Avatar widget
                              Advanced3DAvatar(
                                signText: _currentSign.isNotEmpty ? _currentSign : null,
                                language: _currentLanguage,
                                isAnimating: _isListening || _currentSign.isNotEmpty,
                                isListening: _isListening,
                              ),
                              
                              const SizedBox(height: 16),
                              
                              // Text display
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.9),
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 5,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _currentLanguage == 'en' ? 'Recognized Text' : 'النص المعترف به',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue.shade800,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  
                                  // Partial text
                                  if (_partialText.isNotEmpty) ...[
                                    Text(
                                      _currentLanguage == 'en' ? 'Partial:' : 'جزئي:',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(8),
                                      margin: const EdgeInsets.only(bottom: 8),
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade50,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Colors.blue.shade200),
                                      ),
                                      child: Text(
                                        _partialText,
                                        style: TextStyle(
                                          color: Colors.blue.shade800,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                  
                                  // Final text
                                  if (_finalText.isNotEmpty) ...[
                                    Text(
                                      _currentLanguage == 'en' ? 'Final:' : 'نهائي:',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.green.shade50,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Colors.green.shade200),
                                      ),
                                      child: Text(
                                        _finalText,
                                        style: TextStyle(
                                          color: Colors.green.shade800,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                  
                                  // No text yet
                                  if (_partialText.isEmpty && _finalText.isEmpty) ...[
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade50,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Colors.grey.shade200),
                                      ),
                                      child: Column(
                                        children: [
                                          Icon(
                                            Icons.mic_none,
                                            size: 48,
                                            color: Colors.grey.shade400,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            _isInitialized 
                                                ? (_currentLanguage == 'en' ? 'No speech input yet' : 'لا يوجد إدخال صوتي بعد')
                                                : (_currentLanguage == 'en' ? 'Initializing...' : 'جاري التهيئة...'),
                                            style: TextStyle(
                                              color: Colors.grey.shade500,
                                              fontSize: 16,
                                            ),
                                          ),
                                          if (_isInitialized) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              _currentLanguage == 'en' ? 'Tap the microphone to start' : 'اضغط على الميكروفون للبدء',
                                              style: TextStyle(
                                                color: Colors.grey.shade400,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

 