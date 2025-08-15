import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

/// Real STT Service with Google Meet-style permission handling
class RealSTTService {
  final SpeechToText _speechToText = SpeechToText();
  bool _isInitialized = false;
  String _currentLanguage = 'en';

  /// Initialize the STT service
  Future<bool> initialize() async {
    try {
      print('🎤 Initializing Real STT Service...');
      
      // Check microphone permission first
      final micPermission = await Permission.microphone.status;
      print('🎤 Microphone permission status: $micPermission');
      
      if (micPermission.isDenied) {
        print('🎤 Requesting microphone permission...');
        final result = await Permission.microphone.request();
        print('🎤 Permission request result: $result');
        
        if (result.isDenied || result.isPermanentlyDenied) {
          print('❌ Microphone permission denied');
          return false;
        }
      }
      
      if (micPermission.isPermanentlyDenied) {
        print('❌ Microphone permission permanently denied');
        return false;
      }
      
      // Initialize speech to text
      final available = await _speechToText.initialize(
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

  /// Check if microphone permission is granted
  Future<bool> hasMicrophonePermission() async {
    try {
      final status = await Permission.microphone.status;
      print('🎤 Current microphone permission: $status');
      return status.isGranted;
    } catch (e) {
      print('❌ Error checking permission: $e');
      return false;
    }
  }

  /// Start listening with proper permission check
  Future<bool> startListening({
    required Function(String) onResult,
    required Function(String) onFinalResult,
    required VoidCallback onListeningComplete,
  }) async {
    try {
      if (!_isInitialized) {
        print('❌ STT not initialized');
        return false;
      }
      
      // Double-check permission before starting
      if (!await hasMicrophonePermission()) {
        print('❌ No microphone permission');
        return false;
      }
      
      print('🎤 Starting real STT listening...');
      
      final success = await _speechToText.listen(
        onResult: (result) {
          if (result.finalResult) {
            print('🎤 Final result: ${result.recognizedWords}');
            onFinalResult(result.recognizedWords);
          } else {
            print('🎤 Partial result: ${result.recognizedWords}');
            onResult(result.recognizedWords);
          }
        },
        localeId: _currentLanguage == 'en' ? 'en_US' : 'ar_SA',
        listenMode: ListenMode.confirmation,
        partialResults: true,
        onDevice: false,
      );
      
      if (success) {
        print('✅ Real STT listening started');
        return true;
      } else {
        print('❌ Failed to start listening');
        return false;
      }
    } catch (e) {
      print('❌ Start listening failed: $e');
      return false;
    }
  }

  /// Stop listening
  Future<void> stopListening() async {
    try {
      await _speechToText.stop();
      print('✅ Real STT listening stopped');
    } catch (e) {
      print('❌ Stop listening failed: $e');
    }
  }

  /// Set language
  Future<void> setLanguage(String language) async {
    _currentLanguage = language;
    print('🌍 STT language set to: $language');
  }

  /// Dispose resources
  void dispose() {
    try {
      _speechToText.cancel();
      print('✅ Real STT Service disposed');
    } catch (e) {
      print('⚠️ Dispose warning: $e');
    }
  }
} 