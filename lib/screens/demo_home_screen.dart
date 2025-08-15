import 'package:flutter/material.dart';
import '../services/real_stt_service.dart';
import '../services/simulated_stt_service.dart';
import '../services/tts_service.dart';
import '../services/sign_mapping.dart';
import '../widgets/cloud_3d_avatar.dart';
import '../widgets/permission_dialog.dart';

class DemoHomeScreen extends StatefulWidget {
  const DemoHomeScreen({super.key});

  @override
  State<DemoHomeScreen> createState() => _DemoHomeScreenState();
}

class _DemoHomeScreenState extends State<DemoHomeScreen> with WidgetsBindingObserver {
  // Services
  final RealSTTService _realSTTService = RealSTTService();
  final SimulatedSTTService _simulatedSTTService = SimulatedSTTService();
  final TTSService _ttsService = TTSService();
  
  // State
  String _currentLanguage = 'en';
  bool _isListening = false;
  bool _isAnimating = false;
  String _recognizedText = '';
  String _signAsset = '';
  bool _realSTTReady = false;
  bool _isDemoMode = true; // Start with demo mode
  
  // Crash prevention
  bool _isInitialized = false;
  bool _hasError = false;
  String _errorMessage = '';
  int _initializationRetries = 0;
  static const int _maxRetries = 3;

  @override
  void initState() {
    super.initState();
    
    // Add lifecycle observer
    WidgetsBinding.instance.addObserver(this);
    
    print('🎬 DEMO HOME SCREEN IS RUNNING!');
    
    // Safe initialization with retry logic
    _safeInitialize();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    
    try {
      _realSTTService.dispose();
      _simulatedSTTService.stopListening();
    } catch (e) {
      print('⚠️ Dispose warning: $e');
    }
    
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    // Handle app lifecycle changes to prevent crashes
    switch (state) {
      case AppLifecycleState.paused:
        _pauseServices();
        break;
      case AppLifecycleState.resumed:
        _resumeServices();
        break;
      case AppLifecycleState.inactive:
        _pauseServices();
        break;
      case AppLifecycleState.detached:
        _cleanupServices();
        break;
      default:
        break;
    }
  }

  /// Safe initialization with error handling and retries
  Future<void> _safeInitialize() async {
    try {
      setState(() {
        _isInitialized = false;
        _hasError = false;
        _errorMessage = '';
      });

      // Initialize services one by one with error handling
      await _initializeTTS();
      await _initializeSignMapping();
      await _initializeRealSTT();

      setState(() {
        _isInitialized = true;
      });

      print('✅ All services initialized successfully');
    } catch (e) {
      print('❌ Service initialization failed: $e');
      
      if (_initializationRetries < _maxRetries) {
        _initializationRetries++;
        print('🔄 Retrying initialization (${_initializationRetries}/$_maxRetries)...');
        
        // Wait before retry
        await Future.delayed(Duration(seconds: _initializationRetries));
        _safeInitialize();
      } else {
        setState(() {
          _hasError = true;
          _errorMessage = 'Some services failed to initialize. Demo mode will still work.';
        });
        
        // Continue with limited functionality
        setState(() {
          _isInitialized = true;
        });
      }
    }
  }

  /// Initialize TTS service safely
  Future<void> _initializeTTS() async {
    try {
      await _ttsService.initialize();
      await _ttsService.setLanguage(_currentLanguage);
      print('✅ TTS initialized');
    } catch (e) {
      print('⚠️ TTS initialization warning: $e');
      // Continue without TTS
    }
  }

  /// Initialize Sign Mapping service safely
  Future<void> _initializeSignMapping() async {
    try {
      await SignMappingService.initialize();
      print('✅ Sign Mapping initialized');
    } catch (e) {
      print('⚠️ Sign Mapping initialization warning: $e');
      // Continue without sign mapping
    }
  }

  /// Initialize Real STT service safely
  Future<void> _initializeRealSTT() async {
    try {
      _realSTTReady = await _realSTTService.initialize();
      if (_realSTTReady) {
        await _realSTTService.setLanguage(_currentLanguage);
        print('✅ Real STT ready for use');
      } else {
        print('⚠️ Real STT not available, using demo mode');
      }
    } catch (e) {
      print('⚠️ Real STT initialization warning: $e');
      _realSTTReady = false;
    }
  }

  /// Pause services when app is backgrounded
  void _pauseServices() {
    try {
      if (_isListening) {
        _stopListening();
      }
    } catch (e) {
      print('⚠️ Pause services warning: $e');
    }
  }

  /// Resume services when app is foregrounded
  void _resumeServices() {
    try {
      // Re-initialize if needed
      if (!_isInitialized) {
        _safeInitialize();
      }
    } catch (e) {
      print('⚠️ Resume services warning: $e');
    }
  }

  /// Cleanup services when app is detached
  void _cleanupServices() {
    try {
      _realSTTService.dispose();
      _simulatedSTTService.stopListening();
    } catch (e) {
      print('⚠️ Cleanup services warning: $e');
    }
  }

  /// Toggle between real STT and demo mode
  void _toggleSTTMode() {
    try {
      setState(() {
        _isDemoMode = !_isDemoMode;
        if (_isDemoMode) {
          _stopListening();
        }
      });
      
      if (_isDemoMode) {
        _showSnackBar('🎭 Demo Mode: Use demo button to test without mic');
      } else {
        _showSnackBar('🎤 Real STT Mode: Click mic button to start listening');
      }
    } catch (e) {
      print('❌ Toggle STT mode failed: $e');
      _showSnackBar('❌ Failed to switch modes. Please try again.');
    }
  }

  /// Start listening (real STT or demo)
  Future<void> _startListening() async {
    if (_isListening) return;
    
    try {
      if (_isDemoMode) {
        _startDemoMode();
      } else {
        await _startRealSTT();
      }
    } catch (e) {
      print('❌ Start listening failed: $e');
      _showSnackBar('❌ Failed to start listening. Please try again.');
      
      // Fallback to demo mode
      setState(() {
        _isDemoMode = true;
        _isListening = false;
        _isAnimating = false;
      });
    }
  }

  /// Start demo mode
  void _startDemoMode() {
    try {
      print('🎭 Starting demo mode...');
      
      setState(() {
        _isAnimating = true;
        _isListening = true;
        _recognizedText = ''; // Clear previous text
        _isDemoMode = true; // Ensure demo mode is active
      });
      
      // Simulate STT with demo phrases
      _simulatedSTTService.onPartialResult = (text) {
        if (mounted) {
          setState(() {
            _recognizedText = text;
          });
        }
      };
      
      _simulatedSTTService.onFinalResult = (text) {
        if (mounted) {
          setState(() {
            _recognizedText = text;
            _isListening = false;
            _isAnimating = false;
          });
          _processRecognizedText(text);
        }
      };
      
      // Start with a demo phrase and simulate real-time typing
      _simulateRealTimeSTT();
      
      // Ensure simulated STT service is ready
      try {
        _simulatedSTTService.startListening();
        print('✅ Demo mode started successfully');
      } catch (e) {
        print('⚠️ Simulated STT service failed: $e');
        // Continue with manual simulation
        _simulateRealTimeSTT();
      }
    } catch (e) {
      print('❌ Demo mode failed: $e');
      setState(() {
        _isListening = false;
        _isAnimating = false;
      });
      _showSnackBar('❌ Demo mode failed. Please try again.');
    }
  }

  /// Simulate real-time STT typing effect
  void _simulateRealTimeSTT() {
    final demoPhrase = _currentLanguage == 'en' 
      ? 'Hello! This is a demo of the sign language system. I can recognize speech and convert it to sign language gestures.'
      : 'مرحباً! هذه تجربة لنظام لغة الإشارة. يمكنني التعرف على الكلام وتحويله إلى إيماءات لغة الإشارة.';
    
    final words = demoPhrase.split(' ');
    String currentText = '';
    
    for (int i = 0; i < words.length; i++) {
      Future.delayed(Duration(milliseconds: 200 * i), () {
        if (mounted) {
          setState(() {
            currentText += (i == 0 ? '' : ' ') + words[i];
            _recognizedText = currentText;
          });
          
          // Keep avatar animating during typing
          if (i < words.length - 1) {
            setState(() {
              _isAnimating = true;
            });
          }
        }
      });
    }
    
    // Stop animation after typing is complete
    Future.delayed(Duration(milliseconds: 200 * words.length + 1000), () {
      if (mounted) {
        setState(() {
          _isAnimating = false;
          _isListening = false;
        });
      }
    });
  }

  /// Start real STT with permission handling
  Future<void> _startRealSTT() async {
    try {
      print('🎤 Starting real STT...');
      
      // Check if we already have permission
      final hasPermission = await _realSTTService.hasMicrophonePermission();
      if (hasPermission) {
        print('✅ Microphone permission already granted');
      } else {
        print('❌ No microphone permission, requesting...');
        // Don't show dialog here, let the service handle it
      }
      
      setState(() {
        _isListening = true;
        _isAnimating = true;
        _isDemoMode = false; // Switch to real STT mode
      });
      
      final success = await _realSTTService.startListening(
        onResult: (text) {
          if (mounted) {
            setState(() {
              _recognizedText = text;
            });
          }
        },
        onFinalResult: (text) {
          if (mounted) {
            setState(() {
              _recognizedText = text;
              _isListening = false;
              _isAnimating = false;
            });
            _processRecognizedText(text);
          }
        },
        onListeningComplete: () {
          if (mounted) {
            setState(() {
              _isListening = false;
              _isAnimating = false;
            });
          }
        },
      );
      
      if (!success) {
        print('❌ Real STT failed to start');
        setState(() {
          _isListening = false;
          _isAnimating = false;
          _isDemoMode = true; // Fallback to demo mode
        });
        
        // Only show permission dialog if we don't have permission
        if (!hasPermission) {
          _showSimplePermissionRequest();
        } else {
          _showSnackBar(_currentLanguage == 'en' 
            ? '❌ STT failed to start. Please try again.' 
            : '❌ فشل في بدء التعرف الصوتي. يرجى المحاولة مرة أخرى.');
        }
      } else {
        print('✅ Real STT started successfully');
        _showSnackBar(_currentLanguage == 'en' 
          ? '🎤 Listening... Speak now!' 
          : '🎤 يستمع... تحدث الآن!');
      }
    } catch (e) {
      print('❌ Real STT failed: $e');
      setState(() {
        _isListening = false;
        _isAnimating = false;
        _isDemoMode = true; // Fallback to demo mode
      });
      _showSnackBar(_currentLanguage == 'en' 
        ? '❌ STT failed: $e' 
        : '❌ فشل التعرف الصوتي: $e');
    }
  }

  /// Show simple permission request
  void _showSimplePermissionRequest() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.mic, color: Colors.blue.shade600),
            const SizedBox(width: 8),
            Text(_currentLanguage == 'en' ? 'Microphone Access' : 'الوصول إلى الميكروفون'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _currentLanguage == 'en'
                ? 'This app needs microphone access for speech recognition. Please grant permission in your device settings.'
                : 'هذا التطبيق يحتاج إلى الوصول إلى الميكروفون للتعرف الصوتي. يرجى منح الإذن في إعدادات جهازك.',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _currentLanguage == 'en' ? '📱 How to Grant Permission:' : '📱 كيفية منح الإذن:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _currentLanguage == 'en' 
                      ? '1. Go to Device Settings\n2. Find "Apps" or "Application Manager"\n3. Find this app\n4. Tap "Permissions"\n5. Enable "Microphone"'
                      : '1. اذهب إلى إعدادات الجهاز\n2. ابحث عن "التطبيقات"\n3. ابحث عن هذا التطبيق\n4. اضغط على "الأذونات"\n5. فعّل "الميكروفون"',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _showSnackBar(_currentLanguage == 'en' 
                ? '🎭 Using demo mode instead' 
                : '🎭 استخدام وضع التجربة بدلاً من ذلك');
              setState(() {
                _isDemoMode = true;
                _isListening = false;
                _isAnimating = false;
              });
            },
            child: Text(_currentLanguage == 'en' ? '🎭 Use Demo Mode' : '🎭 استخدام وضع التجربة'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _showSnackBar(_currentLanguage == 'en'
                ? '✅ Please check device settings and try again'
                : '✅ يرجى التحقق من إعدادات الجهاز والمحاولة مرة أخرى');
            },
            child: Text(_currentLanguage == 'en' ? 'OK' : 'حسناً'),
          ),
        ],
      ),
    );
  }

  /// Stop listening
  void _stopListening() {
    try {
      if (_isDemoMode) {
        _simulatedSTTService.stopListening();
      } else {
        _realSTTService.stopListening();
      }
      
      setState(() {
        _isListening = false;
        _isAnimating = false;
      });
    } catch (e) {
      print('⚠️ Stop listening warning: $e');
      setState(() {
        _isListening = false;
        _isAnimating = false;
      });
    }
  }

  /// Process recognized text
  Future<void> _processRecognizedText(String text) async {
    if (text.isEmpty) return;
    
    try {
      // Get sign language mapping
      final signAsset = SignMappingService.mapTextToSignAsset(text, language: _currentLanguage);
      if (mounted) {
        setState(() {
          _signAsset = signAsset;
        });
      }
      
      // Speak the recognized text
      try {
        await _ttsService.speak(text);
      } catch (e) {
        print('⚠️ TTS failed: $e');
        // Continue without TTS
      }
    } catch (e) {
      print('❌ Error processing text: $e');
    }
  }

  /// Switch language
  Future<void> _switchLanguage() async {
    try {
      final newLanguage = _currentLanguage == 'en' ? 'ar' : 'en';
      
      setState(() {
        _currentLanguage = newLanguage;
        // Clear previous text when switching languages
        _recognizedText = '';
        _signAsset = '';
      });
      
      // Update services
      try {
        await _ttsService.setLanguage(newLanguage);
      } catch (e) {
        print('⚠️ TTS language switch failed: $e');
      }
      
      if (_realSTTReady) {
        try {
          await _realSTTService.setLanguage(newLanguage);
        } catch (e) {
          print('⚠️ STT language switch failed: $e');
        }
      }
      
      _showSnackBar('🌍 Language switched to ${newLanguage == 'en' ? 'English' : 'Arabic'}');
    } catch (e) {
      print('❌ Language switch failed: $e');
      _showSnackBar('❌ Failed to switch language. Please try again.');
    }
  }

  /// Get localized text based on current language
  String _getLocalizedText(String englishText, String arabicText) {
    return _currentLanguage == 'en' ? englishText : arabicText;
  }

  /// Get localized app title
  String _getAppTitle() {
    return _currentLanguage == 'en' ? '🎤 Sign Language STT' : '🎤 تحويل الكلام إلى لغة الإشارة';
  }

  /// Get localized mode text
  String _getModeText() {
    if (_isDemoMode) {
      return _currentLanguage == 'en' ? 'Demo Mode' : 'وضع التجربة';
    } else {
      return _currentLanguage == 'en' ? 'Real STT Mode' : 'وضع التعرف الصوتي الحقيقي';
    }
  }

  /// Get localized mode description
  String _getModeDescription() {
    if (_isDemoMode) {
      return _currentLanguage == 'en' 
        ? 'Click Demo button to test without microphone'
        : 'اضغط على زر التجربة للاختبار بدون ميكروفون';
    } else {
      return _currentLanguage == 'en'
        ? 'Click microphone button to start real speech recognition'
        : 'اضغط على زر الميكروفون لبدء التعرف الصوتي الحقيقي';
    }
  }

  /// Show microphone permission dialog
  Future<void> _showMicrophonePermissionDialog() async {
    try {
      await showMicrophonePermissionDialog(
        context: context,
        onGranted: () {
          _showSnackBar('✅ Microphone permission granted! Try STT again.');
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) {
              _startRealSTT();
            }
          });
        },
        onDenied: () {
          _showSnackBar('❌ Microphone permission denied. Using demo mode.');
          setState(() {
            _isDemoMode = true;
          });
        },
      );
    } catch (e) {
      print('❌ Permission dialog failed: $e');
      _showSnackBar('❌ Permission request failed. Using demo mode.');
      setState(() {
        _isDemoMode = true;
      });
    }
  }

  /// Show snackbar safely
  void _showSnackBar(String message) {
    try {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      print('⚠️ Snackbar failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show error state if initialization failed
    if (_hasError) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('⚠️ Initialization Warning'),
          backgroundColor: Colors.orange.shade600,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 80,
                  color: Colors.orange.shade600,
                ),
                const SizedBox(height: 24),
                Text(
                  'Some services failed to initialize',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade800,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _errorMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: _safeInitialize,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry Initialization'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _hasError = false;
                      _isInitialized = true;
                    });
                  },
                  child: const Text('Continue with Limited Features'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Show loading state if not initialized
    if (!_isInitialized) {
      return Scaffold(
        backgroundColor: Colors.blue.shade50,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade600),
              ),
              const SizedBox(height: 24),
              Text(
                'Initializing Sign Language System...',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.blue.shade800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please wait while we prepare everything',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.blue.shade600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Main app interface
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _getAppTitle(),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: _isDemoMode ? Colors.orange.shade600 : Colors.blue.shade600,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _toggleSTTMode,
            icon: Icon(_isDemoMode ? Icons.mic_off : Icons.mic),
            tooltip: _isDemoMode ? 'Switch to Real STT' : 'Switch to Demo Mode',
          ),
          IconButton(
            onPressed: _switchLanguage,
            icon: Icon(_currentLanguage == 'en' ? Icons.language : Icons.translate),
            tooltip: 'Switch Language',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Mode Indicator
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _isDemoMode ? Colors.orange.shade50 : Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _isDemoMode ? Colors.orange.shade200 : Colors.blue.shade200,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isDemoMode ? Icons.play_circle : Icons.mic,
                      color: _isDemoMode ? Colors.orange.shade600 : Colors.blue.shade600,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getModeText(),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _isDemoMode ? Colors.orange.shade800 : Colors.blue.shade800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _getModeDescription(),
                            style: TextStyle(
                              fontSize: 14,
                              color: _isDemoMode ? Colors.orange.shade700 : Colors.blue.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // 3D Avatar with error boundary
              Builder(
                builder: (context) {
                  try {
                    return Cloud3DAvatar(
                      language: _currentLanguage,
                      isAnimating: _isAnimating,
                      isListening: _isListening,
                      preferredCategory: 'human',
                      preferredType: 'male_professional',
                      onAvatarChanged: () {
                        // Handle avatar change
                        print('🎭 Avatar changed to: $_currentLanguage');
                      },
                    );
                  } catch (e) {
                    print('⚠️ 3D Avatar error: $e');
                    return Container(
                      height: 300,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.accessibility_new,
                              size: 60,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '3D Avatar Unavailable',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Demo mode will still work',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                },
              ),
              
              const SizedBox(height: 24),
              
              // STT Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      try {
                        print('🎭 Demo button pressed');
                        _startDemoMode();
                      } catch (e) {
                        print('❌ Demo button error: $e');
                        _showSnackBar(_currentLanguage == 'en' 
                          ? '❌ Demo failed. Please try again.' 
                          : '❌ فشلت التجربة. يرجى المحاولة مرة أخرى.');
                      }
                    },
                    icon: const Icon(Icons.play_circle),
                    label: Text(_currentLanguage == 'en' ? 'Demo' : 'تجربة'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  
                  if (!_isDemoMode)
                    ElevatedButton.icon(
                      onPressed: _isListening ? _stopListening : _startListening,
                      icon: Icon(_isListening ? Icons.stop : Icons.mic),
                      label: Text(_isListening ? 'Stop' : 'Start STT'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isListening ? Colors.red.shade600 : Colors.blue.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Recognized Text Display
              if (_recognizedText.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.hearing, color: Colors.green.shade600),
                          const SizedBox(width: 8),
                          Text(
                            _currentLanguage == 'en' ? 'Recognized Text:' : 'النص المعترف به:',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _recognizedText,
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.green.shade700,
                        ),
                        textAlign: _currentLanguage == 'ar' ? TextAlign.right : TextAlign.left,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.language, color: Colors.green.shade600, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            _currentLanguage == 'en' ? 'Language: English' : 'اللغة: العربية',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              
              const SizedBox(height: 24),
              
              // Status Information
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentLanguage == 'en' ? 'Status Information' : 'معلومات الحالة',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildStatusRow(
                      _currentLanguage == 'en' ? 'Current Mode' : 'الوضع الحالي', 
                      _getModeText()
                    ),
                    _buildStatusRow(
                      _currentLanguage == 'en' ? 'Language' : 'اللغة', 
                      _currentLanguage == 'en' ? 'English' : 'العربية'
                    ),
                    _buildStatusRow(
                      _currentLanguage == 'en' ? 'STT Status' : 'حالة التعرف الصوتي', 
                      _isListening ? (_currentLanguage == 'en' ? 'Listening...' : 'يستمع...') : (_currentLanguage == 'en' ? 'Idle' : 'خامل')
                    ),
                    _buildStatusRow(
                      _currentLanguage == 'en' ? 'Real STT Ready' : 'التعرف الصوتي جاهز', 
                      _realSTTReady ? (_currentLanguage == 'en' ? 'Yes' : 'نعم') : (_currentLanguage == 'en' ? 'No' : 'لا')
                    ),
                    _buildStatusRow(
                      _currentLanguage == 'en' ? 'Avatar Status' : 'حالة الصورة الرمزية', 
                      _isAnimating ? (_currentLanguage == 'en' ? 'Animating' : 'يتحرك') : (_currentLanguage == 'en' ? 'Idle' : 'خامل')
                    ),
                    _buildStatusRow(
                      _currentLanguage == 'en' ? 'App Status' : 'حالة التطبيق', 
                      _isInitialized ? (_currentLanguage == 'en' ? 'Ready' : 'جاهز') : (_currentLanguage == 'en' ? 'Initializing...' : 'جاري التهيئة...')
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}

 