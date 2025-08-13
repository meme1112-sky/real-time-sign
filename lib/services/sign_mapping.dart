import 'dart:convert';
import 'package:flutter/services.dart';

class SignMappingService {
  static Map<String, dynamic>? _signMap;
  static bool _isInitialized = false;
  
  static const String FALLBACK_FINGERSPELL = 'FALLBACK_FINGERSPELL';
  static const String ASSET_PATH = 'assets/signs/';
  
  /// Initialize the sign mapping service by loading the JSON file
  static Future<bool> initialize() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/sign_map.json');
      _signMap = json.decode(jsonString) as Map<String, dynamic>;
      _isInitialized = true;
      print('SignMappingService: Loaded ${_signMap!.length} sign mappings');
      return true;
    } catch (e) {
      print('SignMappingService: Error loading sign map: $e');
      _isInitialized = false;
      return false;
    }
  }
  
  /// Map input text to sign asset with language support
  static String mapTextToSignAsset(String text, {String language = 'en'}) {
    if (!_isInitialized || _signMap == null) {
      print('SignMappingService: Not initialized');
      return FALLBACK_FINGERSPELL;
    }
    
    final normalizedText = _normalizeText(text);
    
    // First try exact match
    if (_signMap!.containsKey(normalizedText)) {
      final signData = _signMap![normalizedText];
      if (signData is Map<String, dynamic> && signData.containsKey('asset')) {
        return '$ASSET_PATH${signData['asset']}';
      }
    }
    
    // Try partial match
    for (String key in _signMap!.keys) {
      if (normalizedText.contains(key) || key.contains(normalizedText)) {
        final signData = _signMap![key];
        if (signData is Map<String, dynamic> && signData.containsKey('asset')) {
          print('SignMappingService: Partial match found for "$text" -> "$key"');
          return '$ASSET_PATH${signData['asset']}';
        }
      }
    }
    
    // Try word-by-word matching
    final words = normalizedText.split(' ');
    for (String word in words) {
      if (word.length > 2 && _signMap!.containsKey(word)) {
        final signData = _signMap![word];
        if (signData is Map<String, dynamic> && signData.containsKey('asset')) {
          print('SignMappingService: Word match found for "$text" -> "$word"');
          return '$ASSET_PATH${signData['asset']}';
        }
      }
    }
    
    print('SignMappingService: No match found for "$text"');
    return FALLBACK_FINGERSPELL;
  }
  
  /// Get sign data for a specific text (including translations)
  static Map<String, dynamic>? getSignData(String text) {
    if (!_isInitialized || _signMap == null) return null;
    
    final normalizedText = _normalizeText(text);
    
    if (_signMap!.containsKey(normalizedText)) {
      return _signMap![normalizedText] as Map<String, dynamic>;
    }
    
    return null;
  }
  
  /// Get all signs in a specific category
  static List<Map<String, dynamic>> getSignsByCategory(String category) {
    if (!_isInitialized || _signMap == null) return [];
    
    final List<Map<String, dynamic>> categorySigns = [];
    
    _signMap!.forEach((key, value) {
      if (value is Map<String, dynamic> && 
          value['category'] == category) {
        categorySigns.add({
          'key': key,
          ...value,
        });
      }
    });
    
    return categorySigns;
  }
  
  /// Get all available categories
  static List<String> getAvailableCategories() {
    if (!_isInitialized || _signMap == null) return [];
    
    final Set<String> categories = {};
    
    _signMap!.forEach((key, value) {
      if (value is Map<String, dynamic> && value.containsKey('category')) {
        categories.add(value['category']);
      }
    });
    
    return categories.toList()..sort();
  }
  
  /// Search signs by text in both languages
  static List<Map<String, dynamic>> searchSigns(String query) {
    if (!_isInitialized || _signMap == null) return [];
    
    final normalizedQuery = _normalizeText(query);
    final List<Map<String, dynamic>> results = [];
    
    _signMap!.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        final enText = _normalizeText(value['en'] ?? '');
        final arText = value['ar'] ?? '';
        
        if (enText.contains(normalizedQuery) || 
            arText.contains(normalizedQuery) ||
            key.contains(normalizedQuery)) {
          results.add({
            'key': key,
            ...value,
          });
        }
      }
    });
    
    return results;
  }
  
  /// Get random sign for demo purposes
  static Map<String, dynamic>? getRandomSign() {
    if (!_isInitialized || _signMap == null || _signMap!.isEmpty) return null;
    
    final keys = _signMap!.keys.toList();
    final randomKey = keys[DateTime.now().millisecondsSinceEpoch % keys.length];
    
    if (_signMap!.containsKey(randomKey)) {
      return {
        'key': randomKey,
        ..._signMap![randomKey],
      };
    }
    
    return null;
  }
  
  /// Normalize text for matching (lowercase, trim, remove punctuation)
  static String _normalizeText(String text) {
    return text.toLowerCase().trim().replaceAll(RegExp(r'[^\w\s]'), '');
  }
  
  /// Get fallback asset path
  static String get fallbackAsset => '$ASSET_PATH${FALLBACK_FINGERSPELL}';
  
  /// Get asset path prefix
  static String get assetPath => ASSET_PATH;
  
  /// Check if service is initialized
  static bool get isInitialized => _isInitialized;
  
  /// Get total number of available signs
  static int get totalSigns => _signMap?.length ?? 0;
} 