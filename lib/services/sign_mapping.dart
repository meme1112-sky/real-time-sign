import 'dart:convert';
import 'package:flutter/services.dart';

class SignMappingService {
  static const String _fallbackAsset = 'FALLBACK_FINGERSPELL';
  static const String _assetPath = 'assets/signs/';
  
  static Map<String, String>? _signMap;
  static bool _isInitialized = false;

  /// Initialize the sign mapping service by loading the JSON file
  static Future<bool> initialize() async {
    if (_isInitialized) return true;
    
    try {
      final String jsonString = await rootBundle.loadString('assets/sign_map.json');
      _signMap = Map<String, String>.from(json.decode(jsonString));
      _isInitialized = true;
      print('Sign mapping service initialized with ${_signMap!.length} entries');
      return true;
    } catch (e) {
      print('Failed to initialize sign mapping service: $e');
      _signMap = {};
      _isInitialized = false;
      return false;
    }
  }

  /// Map text to sign asset with normalization and fallback
  static String mapTextToSignAsset(String text) {
    if (!_isInitialized || _signMap == null) {
      print('Sign mapping service not initialized');
      return _fallbackAsset;
    }

    if (text.isEmpty) {
      return _fallbackAsset;
    }

    // Normalize input text
    final normalizedText = _normalizeText(text);
    
    // Check for exact match
    if (_signMap!.containsKey(normalizedText)) {
      final assetName = _signMap![normalizedText]!;
      final fullPath = '$_assetPath$assetName';
      print('Found exact match: "$text" -> "$fullPath"');
      return fullPath;
    }

    // Check for partial matches (contains)
    for (final entry in _signMap!.entries) {
      if (normalizedText.contains(entry.key) || entry.key.contains(normalizedText)) {
        final assetName = entry.value;
        final fullPath = '$_assetPath$assetName';
        print('Found partial match: "$text" -> "$fullPath" (matched: "${entry.key}")');
        return fullPath;
      }
    }

    // Check for word-by-word matching
    final words = normalizedText.split(' ');
    for (final word in words) {
      if (word.length > 2 && _signMap!.containsKey(word)) {
        final assetName = _signMap![word]!;
        final fullPath = '$_assetPath$assetName';
        print('Found word match: "$text" -> "$fullPath" (matched word: "$word")');
        return fullPath;
      }
    }

    print('No match found for: "$text", returning fallback');
    return _fallbackAsset;
  }

  /// Normalize text for matching (lowercase, trim, remove punctuation)
  static String _normalizeText(String text) {
    return text
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[^\w\s]'), '') // Remove punctuation
        .replaceAll(RegExp(r'\s+'), ' '); // Normalize whitespace
  }

  /// Get all available sign mappings
  static Map<String, String>? getAllMappings() {
    return _signMap;
  }

  /// Check if service is initialized
  static bool get isInitialized => _isInitialized;

  /// Get fallback asset identifier
  static String get fallbackAsset => _fallbackAsset;

  /// Get asset path prefix
  static String get assetPath => _assetPath;
} 