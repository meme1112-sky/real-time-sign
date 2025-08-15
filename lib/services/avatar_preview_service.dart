import 'package:flutter/material.dart';

/// Service for managing avatar previews and thumbnails
class AvatarPreviewService {
  // Avatar preview images (placeholder URLs - replace with real ones)
  static const Map<String, String> _avatarPreviews = {
    // Human avatars
    'human_male_professional': 'https://via.placeholder.com/200x300/4A90E2/FFFFFF?text=Male+Professional',
    'human_male_casual': 'https://via.placeholder.com/200x300/7ED321/FFFFFF?text=Male+Casual',
    'human_male_formal': 'https://via.placeholder.com/200x300/9013FE/FFFFFF?text=Male+Formal',
    'human_female_professional': 'https://via.placeholder.com/200x300/F5A623/FFFFFF?text=Female+Professional',
    'human_female_casual': 'https://via.placeholder.com/200x300/50E3C2/FFFFFF?text=Female+Casual',
    'human_female_formal': 'https://via.placeholder.com/200x300/BD10E0/FFFFFF?text=Female+Formal',
    
    // Robot avatars
    'robot_android_professional': 'https://via.placeholder.com/200x300/4A4A4A/FFFFFF?text=Android+Pro',
    'robot_android_casual': 'https://via.placeholder.com/200x300/9B9B9B/FFFFFF?text=Android+Casual',
    'robot_cyborg_professional': 'https://via.placeholder.com/200x300/2C3E50/FFFFFF?text=Cyborg+Pro',
    'robot_cyborg_casual': 'https://via.placeholder.com/200x300/34495E/FFFFFF?text=Cyborg+Casual',
    
    // Animal avatars
    'animal_bird_eagle': 'https://via.placeholder.com/200x300/F39C12/FFFFFF?text=Eagle',
    'animal_bird_phoenix': 'https://via.placeholder.com/200x300/E74C3C/FFFFFF?text=Phoenix',
    'animal_dog_golden': 'https://via.placeholder.com/200x300/F1C40F/FFFFFF?text=Golden+Dog',
    'animal_dog_husky': 'https://via.placeholder.com/200x300/95A5A6/FFFFFF?text=Husky',
    'animal_tiger_bengal': 'https://via.placeholder.com/200x300/E67E22/FFFFFF?text=Bengal+Tiger',
    'animal_tiger_siberian': 'https://via.placeholder.com/200x300/D35400/FFFFFF?text=Siberian+Tiger',
  };

  // Avatar thumbnails (smaller versions)
  static const Map<String, String> _avatarThumbnails = {
    // Human avatars
    'human_male_professional': 'https://via.placeholder.com/100x150/4A90E2/FFFFFF?text=MP',
    'human_male_casual': 'https://via.placeholder.com/100x150/7ED321/FFFFFF?text=MC',
    'human_male_formal': 'https://via.placeholder.com/100x150/9013FE/FFFFFF?text=MF',
    'human_female_professional': 'https://via.placeholder.com/100x150/F5A623/FFFFFF?text=FP',
    'human_female_casual': 'https://via.placeholder.com/100x150/50E3C2/FFFFFF?text=FC',
    'human_female_formal': 'https://via.placeholder.com/100x150/BD10E0/FFFFFF?text=FF',
    
    // Robot avatars
    'robot_android_professional': 'https://via.placeholder.com/100x150/4A4A4A/FFFFFF?text=AP',
    'robot_android_casual': 'https://via.placeholder.com/100x150/9B9B9B/FFFFFF?text=AC',
    'robot_cyborg_professional': 'https://via.placeholder.com/100x150/2C3E50/FFFFFF?text=CP',
    'robot_cyborg_casual': 'https://via.placeholder.com/100x150/34495E/FFFFFF?text=CC',
    
    // Animal avatars
    'animal_bird_eagle': 'https://via.placeholder.com/100x150/F39C12/FFFFFF?text=BE',
    'animal_bird_phoenix': 'https://via.placeholder.com/100x150/E74C3C/FFFFFF?text=BP',
    'animal_dog_golden': 'https://via.placeholder.com/100x150/F1C40F/FFFFFF?text=DG',
    'animal_dog_husky': 'https://via.placeholder.com/100x150/95A5A6/FFFFFF?text=DH',
    'animal_tiger_bengal': 'https://via.placeholder.com/100x150/E67E22/FFFFFF?text=TB',
    'animal_tiger_siberian': 'https://via.placeholder.com/100x150/D35400/FFFFFF?text=TS',
  };

  /// Get preview image URL for avatar
  static String getPreviewUrl(String category, String type) {
    final key = '${category}_$type';
    return _avatarPreviews[key] ?? _getDefaultPreviewUrl();
  }

  /// Get thumbnail URL for avatar
  static String getThumbnailUrl(String category, String type) {
    final key = '${category}_$type';
    return _avatarThumbnails[key] ?? _getDefaultThumbnailUrl();
  }

  /// Get default preview URL
  static String _getDefaultPreviewUrl() {
    return 'https://via.placeholder.com/200x300/CCCCCC/FFFFFF?text=Avatar+Preview';
  }

  /// Get default thumbnail URL
  static String _getDefaultThumbnailUrl() {
    return 'https://via.placeholder.com/100x150/CCCCCC/FFFFFF?text=Avatar';
  }

  /// Get avatar color theme
  static Color getAvatarColor(String category, String type) {
    final key = '${category}_$type';
    
    switch (key) {
      case 'human_male_professional':
        return const Color(0xFF4A90E2); // Blue
      case 'human_male_casual':
        return const Color(0xFF7ED321); // Green
      case 'human_male_formal':
        return const Color(0xFF9013FE); // Purple
      case 'human_female_professional':
        return const Color(0xFFF5A623); // Orange
      case 'human_female_casual':
        return const Color(0xFF50E3C2); // Teal
      case 'human_female_formal':
        return const Color(0xFFBD10E0); // Pink
      case 'robot_android_professional':
        return const Color(0xFF4A4A4A); // Dark Gray
      case 'robot_android_casual':
        return const Color(0xFF9B9B9B); // Light Gray
      case 'robot_cyborg_professional':
        return const Color(0xFF2C3E50); // Dark Blue
      case 'robot_cyborg_casual':
        return const Color(0xFF34495E); // Medium Blue
      case 'animal_bird_eagle':
        return const Color(0xFFF39C12); // Gold
      case 'animal_bird_phoenix':
        return const Color(0xFFE74C3C); // Red
      case 'animal_dog_golden':
        return const Color(0xFFF1C40F); // Yellow
      case 'animal_dog_husky':
        return const Color(0xFF95A5A6); // Gray
      case 'animal_tiger_bengal':
        return const Color(0xFFE67E22); // Orange
      case 'animal_tiger_siberian':
        return const Color(0xFFD35400); // Dark Orange
      default:
        return const Color(0xFFCCCCCC); // Default Gray
    }
  }

  /// Get avatar icon
  static IconData getAvatarIcon(String category) {
    switch (category) {
      case 'human':
        return Icons.person;
      case 'robot':
        return Icons.smart_toy;
      case 'animal':
        return Icons.pets;
      default:
        return Icons.person;
    }
  }

  /// Get avatar description
  static String getAvatarDescription(String category, String type) {
    final key = '${category}_$type';
    
    switch (key) {
      case 'human_male_professional':
        return 'Professional male avatar with business attire';
      case 'human_male_casual':
        return 'Casual male avatar with relaxed style';
      case 'human_male_formal':
        return 'Formal male avatar with elegant attire';
      case 'human_female_professional':
        return 'Professional female avatar with business attire';
      case 'human_female_casual':
        return 'Casual female avatar with relaxed style';
      case 'human_female_formal':
        return 'Formal female avatar with elegant attire';
      case 'robot_android_professional':
        return 'Professional android robot with sleek design';
      case 'robot_android_casual':
        return 'Casual android robot with friendly appearance';
      case 'robot_cyborg_professional':
        return 'Professional cyborg with advanced features';
      case 'robot_cyborg_casual':
        return 'Casual cyborg with approachable design';
      case 'animal_bird_eagle':
        return 'Majestic eagle with realistic animations';
      case 'animal_bird_phoenix':
        return 'Mythical phoenix with magical animations';
      case 'animal_dog_golden':
        return 'Friendly golden retriever with expressive animations';
      case 'animal_dog_husky':
        return 'Playful husky with energetic animations';
      case 'animal_tiger_bengal':
        return 'Powerful Bengal tiger with majestic animations';
      case 'animal_tiger_siberian':
        return 'Mighty Siberian tiger with fierce animations';
      default:
        return 'Professional animated avatar';
    }
  }

  /// Get avatar animations list
  static List<String> getAvatarAnimations(String category, String type) {
    final key = '${category}_$type';
    
    switch (key) {
      case 'human_male_professional':
      case 'human_male_casual':
      case 'human_male_formal':
      case 'human_female_professional':
      case 'human_female_casual':
      case 'human_female_formal':
        return ['idle', 'talking', 'gesturing', 'walking', 'sign_language'];
      case 'robot_android_professional':
      case 'robot_android_casual':
      case 'robot_cyborg_professional':
      case 'robot_cyborg_casual':
        return ['idle', 'talking', 'gesturing', 'flying', 'robot_signs'];
      case 'animal_bird_eagle':
      case 'animal_bird_phoenix':
        return ['idle', 'flying', 'landing', 'gesturing', 'bird_signs'];
      case 'animal_dog_golden':
      case 'animal_dog_husky':
        return ['idle', 'walking', 'tail_wagging', 'gesturing', 'dog_signs'];
      case 'animal_tiger_bengal':
      case 'animal_tiger_siberian':
        return ['idle', 'walking', 'roaring', 'gesturing', 'tiger_signs'];
      default:
        return ['idle', 'talking', 'gesturing'];
    }
  }

  /// Get sign language support for avatar
  static List<String> getSignLanguageSupport(String category, String type) {
    final key = '${category}_$type';
    
    switch (key) {
      case 'human_male_professional':
      case 'human_male_casual':
      case 'human_male_formal':
      case 'human_female_professional':
      case 'human_female_casual':
      case 'human_female_formal':
        return ['ASL', 'BSL', 'Arabic Sign', 'International Sign'];
      case 'robot_android_professional':
      case 'robot_android_casual':
      case 'robot_cyborg_professional':
      case 'robot_cyborg_casual':
        return ['Universal Robot Signs', 'Human Sign Adaptation'];
      case 'animal_bird_eagle':
      case 'animal_bird_phoenix':
      case 'animal_dog_golden':
      case 'animal_dog_husky':
      case 'animal_tiger_bengal':
      case 'animal_tiger_siberian':
        return ['Animal Communication Signs', 'Human Sign Adaptation'];
      default:
        return ['Universal Signs'];
    }
  }
} 