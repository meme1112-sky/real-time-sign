import 'package:flutter/material.dart';
import '../services/stt_service.dart';
import '../services/tts_service.dart';
import '../services/sign_mapping.dart';
import '../widgets/avatar_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final STTService _sttService = STTService();
  final TTSService _ttsService = TTSService();
  
  bool _isListening = false;
  String _selectedMode = '3D Avatar';
  String _statusText = 'Initializing...';
  String _partialText = '';
  String _finalText = '';
  String _errorText = '';
  String _currentLanguage = 'en';
  String _currentSign = '';
  bool _isInitialized = false;
  bool _hasError = false;
  
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeServices();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _initializeServices() async {
    try {
      setState(() {
        _statusText = _currentLanguage == 'en' ? 'Initializing services...' : 'جاري تهيئة الخدمات...';
        _hasError = false;
      });
      
      // Initialize STT service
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
          _hasError = true;
          _errorText = 'Initialization error: $e';
          _statusText = 'Failed to initialize. Please restart the app.';
        });
      }
      print('HomeScreen initialization error: $e');
    }
  }

  void _initializeAnimations() {
    try {
      _pulseController = AnimationController(
        duration: const Duration(seconds: 2),
        vsync: this,
      );
      
      _pulseAnimation = Tween<double>(
        begin: 1.0,
        end: 1.2,
      ).animate(CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ));
    } catch (e) {
      print('Animation initialization error: $e');
    }
  }

  Future<void> _toggleListening() async {
    if (!_isInitialized || _hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Services not ready. Please wait for initialization.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    if (_isListening) {
      await _stopListening();
    } else {
      await _startListening();
    }
  }

  Future<void> _startListening() async {
    try {
      setState(() {
        _isListening = true;
        _statusText = _currentLanguage == 'en' ? 'Listening... Speak now' : 'أستمع... تحدث الآن';
        _errorText = '';
      });
      
      _pulseController.repeat(reverse: true);
      
      final success = await _sttService.startListening(
        onPartialResult: (text) {
          if (mounted) {
            setState(() {
              _partialText = text;
              _statusText = 'Listening: $text';
            });
          }
        },
        onFinalResult: (text) {
          if (mounted) {
            setState(() {
              _finalText = text;
              _partialText = '';
              _statusText = 'Recognized: $text';
            });
            _processRecognizedText(text);
          }
        },
        onError: (error) {
          if (mounted) {
            setState(() {
              _errorText = error;
              _statusText = 'Error: $error';
            });
          }
        },
      );
      
      if (!success) {
        if (mounted) {
          setState(() {
            _isListening = false;
            _statusText = 'Failed to start listening';
          });
          _pulseController.stop();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isListening = false;
          _statusText = 'Error starting listening: $e';
          _errorText = 'Error: $e';
        });
        _pulseController.stop();
      }
    }
  }

  Future<void> _stopListening() async {
    try {
      await _sttService.stopListening();
      if (mounted) {
        setState(() {
          _isListening = false;
          _statusText = _currentLanguage == 'en' ? 'Stopped listening' : 'توقف الاستماع';
        });
        _pulseController.stop();
        _pulseController.reset();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isListening = false;
          _statusText = 'Error stopping listening: $e';
          _errorText = 'Error: $e';
        });
        _pulseController.stop();
        _pulseController.reset();
      }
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
            }
          });
          
          // Speak the recognized text using TTS
          _speakRecognizedText(text, signData);
        }
      }
    } catch (e) {
      print('Error processing recognized text: $e');
    }
  }

  /// Speak the recognized text using TTS
  Future<void> _speakRecognizedText(String text, Map<String, dynamic>? signData) async {
    try {
      if (signData != null && signData.containsKey(_currentLanguage)) {
        // Speak the text in the current language
        final textToSpeak = signData[_currentLanguage] as String;
        await _ttsService.speak(textToSpeak);
        print('TTS speaking: $textToSpeak in $_currentLanguage');
      } else {
        // Fallback: speak the original recognized text
        await _ttsService.speak(text);
        print('TTS speaking fallback: $text in $_currentLanguage');
      }
    } catch (e) {
      print('Error speaking text: $e');
    }
  }

  void _toggleLanguage() {
    setState(() {
      _currentLanguage = _currentLanguage == 'en' ? 'ar' : 'en';
      _statusText = _currentLanguage == 'en' 
          ? 'Language changed to English' 
          : 'تم تغيير اللغة إلى العربية';
    });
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

  @override
  Widget build(BuildContext context) {
    final isRTL = _currentLanguage == 'ar';
    final textDirection = isRTL ? TextDirection.rtl : TextDirection.ltr;
    
    return Directionality(
      textDirection: textDirection,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          title: Text(
            _currentLanguage == 'en' ? 'MVP Sign Language App' : 'تطبيق لغة الإشارة',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.language),
              onPressed: _showLanguageSelector,
              tooltip: _currentLanguage == 'en' ? 'Select Language' : 'اختر اللغة',
            ),
            IconButton(
              icon: const Icon(Icons.clear_all),
              onPressed: _clearText,
              tooltip: _currentLanguage == 'en' ? 'Clear Text' : 'مسح النص',
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Error Display
                if (_hasError) ...[
                  _buildErrorCard(),
                  const SizedBox(height: 20),
                ],
                
                // Language and Mode Selector
                _buildLanguageModeSelector(),
                const SizedBox(height: 20),
                
                // Main Avatar/Display Area
                Expanded(
                  flex: 3,
                  child: _buildMainDisplayArea(),
                ),
                
                const SizedBox(height: 20),
                
                // Voice Input Controls
                _buildVoiceControls(),
                const SizedBox(height: 20),
                
                // Speech Recognition Results
                Expanded(
                  flex: 2,
                  child: _buildSpeechResults(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.error, color: Colors.red[600], size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Initialization Error',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red[700],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _errorText,
                  style: TextStyle(
                    color: Colors.red[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.red[600]),
            onPressed: _initializeServices,
            tooltip: 'Retry',
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageModeSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.settings,
                color: Theme.of(context).primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Settings',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Language',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: _showLanguageSelector,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _currentLanguage == 'en' ? 'English' : 'العربية',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: Theme.of(context).colorScheme.onPrimaryContainer,
                              ),
                            ),
                            Icon(
                              Icons.arrow_drop_down,
                              color: Theme.of(context).colorScheme.onPrimaryContainer,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Display Mode',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: _showModeSelector,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _selectedMode,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: Theme.of(context).colorScheme.onPrimaryContainer,
                              ),
                            ),
                            Icon(
                              Icons.arrow_drop_down,
                              color: Theme.of(context).colorScheme.onPrimaryContainer,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Show language selection dialog
  void _showLanguageSelector() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Select Language',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Text('🇺🇸', style: TextStyle(fontSize: 24)),
                title: const Text('English'),
                subtitle: const Text('English'),
                selected: _currentLanguage == 'en',
                onTap: () {
                  Navigator.of(context).pop();
                  _switchLanguage('en');
                },
              ),
              ListTile(
                leading: Text('🇸🇦', style: TextStyle(fontSize: 24)),
                title: const Text('العربية'),
                subtitle: const Text('Arabic'),
                selected: _currentLanguage == 'ar',
                onTap: () {
                  Navigator.of(context).pop();
                  _switchLanguage('ar');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  /// Show mode selection dialog
  void _showModeSelector() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Select Display Mode',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.gif),
                title: const Text('GIF Mode'),
                subtitle: const Text('Show sign language GIFs'),
                selected: _selectedMode == 'GIF Mode',
                onTap: () {
                  Navigator.of(context).pop();
                  setState(() {
                    _selectedMode = 'GIF Mode';
                  });
                },
              ),
              ListTile(
                leading: const Icon(Icons.person),
                title: const Text('3D Avatar'),
                subtitle: const Text('Show 3D avatar animations'),
                selected: _selectedMode == '3D Avatar',
                onTap: () {
                  Navigator.of(context).pop();
                  setState(() {
                    _selectedMode = '3D Avatar';
                  });
                },
              ),
            ],
          ),
        );
      },
    );
  }

  /// Switch language for both STT and TTS services
  Future<void> _switchLanguage(String newLanguage) async {
    if (_currentLanguage == newLanguage) return;
    
    try {
      setState(() {
        _statusText = 'Switching language to ${newLanguage == 'en' ? 'English' : 'العربية'}...';
      });
      
      // Stop listening if currently listening
      if (_isListening) {
        await _sttService.stopListening();
        setState(() {
          _isListening = false;
        });
      }
      
      // Switch language in STT service
      final sttSuccess = await _sttService.setLanguage(newLanguage);
      
      // Switch language in TTS service
      final ttsSuccess = await _ttsService.setLanguage(newLanguage);
      
      if (sttSuccess && ttsSuccess) {
        setState(() {
          _currentLanguage = newLanguage;
          _statusText = 'Language switched to ${newLanguage == 'en' ? 'English' : 'العربية'}. Ready for voice input...';
        });
        
        // Clear previous results
        _partialText = '';
        _finalText = '';
        _currentSign = '';
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Language switched to ${newLanguage == 'en' ? 'English' : 'العربية'}',
              textAlign: TextAlign.center,
            ),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      } else {
        setState(() {
          _statusText = 'Failed to switch language. Please try again.';
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Failed to switch language. Please try again.',
              textAlign: TextAlign.center,
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _statusText = 'Error switching language: $e';
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error switching language: $e',
            textAlign: TextAlign.center,
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildMainDisplayArea() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: _selectedMode == '3D Avatar'
            ? const AvatarWidget()
            : _buildPlaceholderDisplay(),
      ),
    );
  }

  Widget _buildPlaceholderDisplay() {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.animation,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Display Mode: $_selectedMode',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Content will be displayed here',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceControls() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            _currentLanguage == 'en' ? 'Voice Input' : 'إدخال الصوت',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _isInitialized && !_hasError ? _toggleListening : null,
            child: AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _isListening ? _pulseAnimation.value : 1.0,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: _isListening 
                          ? Theme.of(context).colorScheme.error
                          : (_isInitialized && !_hasError 
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (_isListening 
                              ? Theme.of(context).colorScheme.error
                              : (_isInitialized && !_hasError 
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.grey))
                              .withValues(alpha: 0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Icon(
                      _isListening ? Icons.mic : Icons.mic_none,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _statusText,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSpeechResults() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.record_voice_over,
                color: Theme.of(context).primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Speech Recognition Results',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_partialText.isNotEmpty) ...[
                    _buildResultCard(
                      'Partial Result',
                      _partialText,
                      Icons.pending,
                      Colors.orange,
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_finalText.isNotEmpty) ...[
                    _buildResultCard(
                      'Final Result',
                      _finalText,
                      Icons.check_circle,
                      Colors.green,
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_errorText.isNotEmpty) ...[
                    _buildResultCard(
                      'Error',
                      _errorText,
                      Icons.error,
                      Colors.red,
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_currentSign.isNotEmpty) ...[
                    _buildResultCard(
                      'Current Sign',
                      _currentSign,
                      Icons.gesture,
                      Theme.of(context).primaryColor,
                    ),
                  ],
                  if (_partialText.isEmpty && _finalText.isEmpty && 
                      _errorText.isEmpty && _currentSign.isEmpty) ...[
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isInitialized ? Icons.mic_none : Icons.hourglass_empty,
                            size: 48,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _isInitialized 
                                ? (_currentLanguage == 'en' ? 'No speech input yet' : 'لا يوجد إدخال صوتي بعد')
                                : (_currentLanguage == 'en' ? 'Initializing...' : 'جاري التهيئة...'),
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _isInitialized 
                                ? (_currentLanguage == 'en' ? 'Tap the microphone to start' : 'اضغط على الميكروفون للبدء')
                                : (_currentLanguage == 'en' ? 'Please wait...' : 'يرجى الانتظار...'),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(String title, String content, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
} 