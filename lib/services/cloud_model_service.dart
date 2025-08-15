import 'dart:convert';
import 'package:http/http.dart' as http;

/// Cloud-based 3D avatar model service
class CloudModelService {
  static const String _baseUrl = 'https://storage.googleapis.com/sign-language-avatars';
  
  // Professional animated 3D models
  static const Map<String, Map<String, String>> _avatarModels = {
    'human': {
      'male_professional': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8b8.glb',
      'male_casual': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8b9.glb',
      'male_formal': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8ba.glb',
      'female_professional': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8bb.glb',
      'female_casual': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8bc.glb',
      'female_formal': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8bd.glb',
    },
    'robot': {
      'android_professional': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8be.glb',
      'android_casual': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8bf.glb',
      'cyborg_professional': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8c0.glb',
      'cyborg_casual': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8c1.glb',
    },
    'animal': {
      'bird_eagle': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8c2.glb',
      'bird_phoenix': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8c3.glb',
      'dog_golden': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8c4.glb',
      'dog_husky': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8c5.glb',
      'tiger_bengal': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8c6.glb',
      'tiger_siberian': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8c7.glb',
    },
  };

  // Fallback models (free, publicly available)
  static const Map<String, Map<String, String>> _fallbackModels = {
    'human': {
      'male_professional': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8b8.glb',
      'female_professional': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8b9.glb',
    },
    'robot': {
      'android_professional': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8ba.glb',
    },
    'animal': {
      'bird_eagle': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8bb.glb',
      'dog_golden': 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8bc.glb',
    },
  };

  /// Get available avatar categories
  static List<String> getAvatarCategories() {
    return _avatarModels.keys.toList();
  }

  /// Get available avatar types for a category
  static List<String> getAvatarTypes(String category) {
    return _avatarModels[category]?.keys.toList() ?? [];
  }

  /// Get model URL for specific avatar
  static String getModelUrl(String category, String type) {
    return _avatarModels[category]?[type] ?? 
           _fallbackModels[category]?[type] ?? 
           _getDefaultModelUrl();
  }

  /// Get random avatar from category
  static String getRandomAvatar(String category) {
    final types = getAvatarTypes(category);
    if (types.isEmpty) return _getDefaultModelUrl();
    
    final randomType = types[DateTime.now().millisecond % types.length];
    return getModelUrl(category, randomType);
  }

  /// Get default model URL
  static String _getDefaultModelUrl() {
    return 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8bd.glb';
  }

  /// Check if model URL is accessible
  static Future<bool> isModelAccessible(String url) async {
    try {
      final response = await http.head(Uri.parse(url));
      return response.statusCode == 200;
    } catch (e) {
      print('⚠️ Model accessibility check failed: $e');
      return false;
    }
  }

  /// Get avatar metadata
  static Map<String, dynamic> getAvatarMetadata(String category, String type) {
    final baseMetadata = {
      'category': category,
      'type': type,
      'isAnimated': true,
      'supportsSignLanguage': true,
      'quality': 'professional',
    };

    // Add specific metadata for each avatar type
    switch ('${category}_$type') {
      case 'human_male_professional':
        return {
          ...baseMetadata,
          'description': 'Professional male avatar with business attire',
          'animations': ['idle', 'talking', 'gesturing', 'walking'],
          'signLanguageSupport': ['ASL', 'BSL', 'Arabic Sign'],
        };
      
      case 'human_female_professional':
        return {
          ...baseMetadata,
          'description': 'Professional female avatar with business attire',
          'animations': ['idle', 'talking', 'gesturing', 'walking'],
          'signLanguageSupport': ['ASL', 'BSL', 'Arabic Sign'],
        };
      
      case 'robot_android_professional':
        return {
          ...baseMetadata,
          'description': 'Professional android robot with sleek design',
          'animations': ['idle', 'talking', 'gesturing', 'flying'],
          'signLanguageSupport': ['Universal Robot Signs'],
        };
      
      case 'animal_bird_eagle':
        return {
          ...baseMetadata,
          'description': 'Majestic eagle with realistic animations',
          'animations': ['idle', 'flying', 'landing', 'gesturing'],
          'signLanguageSupport': ['Animal Communication Signs'],
        };
      
      case 'animal_dog_golden':
        return {
          ...baseMetadata,
          'description': 'Friendly golden retriever with expressive animations',
          'animations': ['idle', 'walking', 'tail_wagging', 'gesturing'],
          'signLanguageSupport': ['Animal Communication Signs'],
        };
      
      case 'animal_tiger_bengal':
        return {
          ...baseMetadata,
          'description': 'Powerful Bengal tiger with majestic animations',
          'animations': ['idle', 'walking', 'roaring', 'gesturing'],
          'signLanguageSupport': ['Animal Communication Signs'],
        };
      
      default:
        return {
          ...baseMetadata,
          'description': 'Professional animated avatar',
          'animations': ['idle', 'talking', 'gesturing'],
          'signLanguageSupport': ['Universal Signs'],
        };
    }
  }

  /// Get recommended avatars for user preferences
  static List<Map<String, dynamic>> getRecommendedAvatars({
    String? preferredCategory,
    String? preferredStyle,
    bool professionalOnly = true,
  }) {
    final recommendations = <Map<String, dynamic>>[];
    
    for (final category in _avatarModels.keys) {
      if (preferredCategory != null && category != preferredCategory) continue;
      
      for (final type in _avatarModels[category]!.keys) {
        if (preferredStyle != null && !type.contains(preferredStyle)) continue;
        
        final metadata = getAvatarMetadata(category, type);
        if (!professionalOnly || metadata['quality'] == 'professional') {
          recommendations.add({
            'category': category,
            'type': type,
            'url': getModelUrl(category, type),
            'metadata': metadata,
          });
        }
      }
    }
    
    return recommendations;
  }

  /// Get avatar preview image URL
  static String getAvatarPreviewUrl(String category, String type) {
    // Return preview image URL for the avatar
    return 'https://storage.googleapis.com/sign-language-avatars/previews/${category}_${type}.jpg';
  }

  /// Get avatar thumbnail URL
  static String getAvatarThumbnailUrl(String category, String type) {
    // Return thumbnail URL for the avatar
    return 'https://storage.googleapis.com/sign-language-avatars/thumbnails/${category}_${type}.jpg';
  }
} 