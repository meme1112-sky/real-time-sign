import 'package:flutter/material.dart';
import '../services/tts_service.dart';
import '../services/sign_mapping.dart';

class SignInputPlaceholder extends StatefulWidget {
  const SignInputPlaceholder({super.key});

  @override
  State<SignInputPlaceholder> createState() => _SignInputPlaceholderState();
}

class _SignInputPlaceholderState extends State<SignInputPlaceholder> {
  final TTSService _ttsService = TTSService();
  final List<String> _samplePhrases = [
    'hello',
    'thank you',
    'goodbye',
    'please',
    'sorry',
    'yes',
    'no',
    'help',
    'water',
    'food',
  ];
  
  String? _lastSpokenPhrase;
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    await _ttsService.initialize();
    await SignMappingService.initialize();
  }

  Future<void> _simulateSignInput() async {
    if (_isSpeaking) return;

    // Select a random phrase from the sample list
    final random = _samplePhrases[DateTime.now().millisecondsSinceEpoch % _samplePhrases.length];
    
    setState(() {
      _lastSpokenPhrase = random;
      _isSpeaking = true;
    });

    try {
      // Get the mapped asset path
      final assetPath = SignMappingService.mapTextToSignAsset(random);
      
      // Speak the phrase
      final success = await _ttsService.speak(random);
      
      if (success) {
        print('Successfully spoke: "$random" -> mapped to: "$assetPath"');
      } else {
        print('Failed to speak: "$random"');
      }
    } catch (e) {
      print('Error simulating sign input: $e');
    } finally {
      setState(() {
        _isSpeaking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign Input Placeholder'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Placeholder label
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 48,
                    color: Colors.orange[600],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Placeholder: ML sign recognition will be added in Phase 2.',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.orange[700],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
            
            // Simulate button
            SizedBox(
              width: 250,
              height: 60,
              child: ElevatedButton(
                onPressed: _isSpeaking ? null : _simulateSignInput,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 4,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isSpeaking ? Icons.volume_up : Icons.play_arrow,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _isSpeaking ? 'Speaking...' : 'Simulate sign input',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 40),
            
            // Last spoken phrase display
            if (_lastSpokenPhrase != null) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green[200]!),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 32,
                      color: Colors.green[600],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Last spoken phrase:',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.green[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '"$_lastSpokenPhrase"',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            const SizedBox(height: 40),
            
            // Sample phrases list
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                children: [
                  Text(
                    'Available Sample Phrases:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _samplePhrases.map((phrase) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue[100],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          phrase,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Status indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _isSpeaking ? Icons.volume_up : Icons.volume_off,
                  color: _isSpeaking ? Colors.green : Colors.grey,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  _isSpeaking ? 'TTS Active' : 'TTS Ready',
                  style: TextStyle(
                    fontSize: 14,
                    color: _isSpeaking ? Colors.green : Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
} 