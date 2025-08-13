import 'package:flutter/material.dart';
import 'lib/services/stt_service.dart';
import 'lib/services/tts_service.dart';
import 'lib/services/sign_mapping.dart';

void main() {
  runApp(const BilingualTestApp());
}

class BilingualTestApp extends StatelessWidget {
  const BilingualTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bilingual Test',
      home: const BilingualTestScreen(),
    );
  }
}

class BilingualTestScreen extends StatefulWidget {
  const BilingualTestScreen({super.key});

  @override
  State<BilingualTestScreen> createState() => _BilingualTestScreenState();
}

class _BilingualTestScreenState extends State<BilingualTestScreen> {
  final STTService _sttService = STTService();
  final TTSService _ttsService = TTSService();
  String _currentLanguage = 'en';
  String _testResult = '';

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    try {
      await _sttService.initialize();
      await _ttsService.initialize();
      await SignMappingService.initialize();
      
      setState(() {
        _testResult = 'Services initialized successfully!\n';
        _testResult += 'STT Language: ${_sttService.currentLanguage}\n';
        _testResult += 'TTS Language: ${_ttsService.currentLanguage}\n';
        _testResult += 'Available STT Languages: ${_sttService.supportedLanguagesList.keys.join(', ')}\n';
        _testResult += 'Available TTS Languages: ${_ttsService.supportedLanguagesList.keys.join(', ')}\n';
      });
    } catch (e) {
      setState(() {
        _testResult = 'Error initializing services: $e';
      });
    }
  }

  Future<void> _testLanguageSwitch() async {
    try {
      final newLanguage = _currentLanguage == 'en' ? 'ar' : 'en';
      
      // Test STT language switch
      final sttSuccess = await _sttService.setLanguage(newLanguage);
      
      // Test TTS language switch
      final ttsSuccess = await _ttsService.setLanguage(newLanguage);
      
      if (sttSuccess && ttsSuccess) {
        setState(() {
          _currentLanguage = newLanguage;
          _testResult += '\n✅ Language switched to $newLanguage successfully!\n';
          _testResult += 'STT Language: ${_sttService.currentLanguage}\n';
          _testResult += 'TTS Language: ${_ttsService.currentLanguage}\n';
        });
      } else {
        setState(() {
          _testResult += '\n❌ Failed to switch language to $newLanguage\n';
          _testResult += 'STT Success: $sttSuccess\n';
          _testResult += 'TTS Success: $ttsSuccess\n';
        });
      }
    } catch (e) {
      setState(() {
        _testResult += '\n❌ Error switching language: $e\n';
      });
    }
  }

  Future<void> _testSignMapping() async {
    try {
      final testPhrases = ['hello', 'thank you', 'water'];
      String result = '\n🔍 Testing Sign Mapping:\n';
      
      for (final phrase in testPhrases) {
        final asset = SignMappingService.mapTextToSignAsset(phrase, language: _currentLanguage);
        final data = SignMappingService.getSignData(phrase, language: _currentLanguage);
        
        result += 'Phrase: "$phrase" -> Asset: $asset\n';
        if (data != null) {
          result += '  English: ${data['en']}\n';
          result += '  Arabic: ${data['ar']}\n';
        }
        result += '\n';
      }
      
      setState(() {
        _testResult += result;
      });
    } catch (e) {
      setState(() {
        _testResult += '\n❌ Error testing sign mapping: $e\n';
      });
    }
  }

  Future<void> _testTTS() async {
    try {
      final testText = _currentLanguage == 'en' ? 'Hello, this is a test' : 'مرحبا، هذا اختبار';
      
      setState(() {
        _testResult += '\n🔊 Testing TTS with: $testText\n';
      });
      
      final success = await _ttsService.speak(testText);
      
      setState(() {
        _testResult += success ? '✅ TTS started successfully\n' : '❌ TTS failed to start\n';
      });
    } catch (e) {
      setState(() {
        _testResult += '\n❌ Error testing TTS: $e\n';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bilingual Functionality Test'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Language: ${_currentLanguage == 'en' ? 'English 🇺🇸' : 'العربية 🇸🇦'}',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _testLanguageSwitch,
                            child: const Text('Switch Language'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _testSignMapping,
                            child: const Text('Test Sign Mapping'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _testTTS,
                            child: const Text('Test TTS'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SingleChildScrollView(
                    child: Text(
                      _testResult.isEmpty ? 'Click buttons to test functionality...' : _testResult,
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
} 