import 'sign_language_gesture_library.dart';

/// Maps STT input to appropriate 3D animations for realistic avatar responses
class STTAnimationMapper {
  /// Map STT input to sign language gestures
  static Map<String, List<String>> mapSTTToSignLanguage(String sttInput, String language) {
    final input = sttInput.toLowerCase().trim();
    
    // Get sign language gestures
    final signGestures = SignLanguageGestureLibrary.getSignGestures(input, language);
    
    // Check if we have sign language support
    final hasSignSupport = SignLanguageGestureLibrary.hasSignLanguageSupport(input, language);
    
    if (hasSignSupport) {
      return {
        'primary': signGestures,
        'secondary': ['sign_language_badge', 'accessibility_indicator'],
        'duration': ['2000', '1000'], // milliseconds
        'type': ['sign_language'],
        'language': [language],
      };
    }
    
    // Fallback to general animations if no sign language support
    return mapSTTToAnimations(input);
  }
  
  /// Map STT input to animation sequences (fallback)
  static Map<String, List<String>> mapSTTToAnimations(String sttInput) {
    final input = sttInput.toLowerCase().trim();
    
    // Question patterns
    if (_isQuestion(input)) {
      return _getQuestionAnimations(input);
    }
    
    // Greeting patterns
    if (_isGreeting(input)) {
      return _getGreetingAnimations(input);
    }
    
    // Thank you patterns
    if (_isThankYou(input)) {
      return _getThankYouAnimations(input);
    }
    
    // Name-related patterns
    if (_isNameRelated(input)) {
      return _getNameRelatedAnimations(input);
    }
    
    // Default response
    return _getDefaultAnimations(input);
  }
  
  /// Check if input is a question
  static bool _isQuestion(String input) {
    final questionWords = ['what', 'how', 'why', 'when', 'where', 'who', 'which', '?'];
    return questionWords.any((word) => input.contains(word));
  }
  
  /// Check if input is a greeting
  static bool _isGreeting(String input) {
    final greetingWords = ['hello', 'hi', 'hey', 'good morning', 'good afternoon', 'good evening'];
    return greetingWords.any((word) => input.contains(word));
  }
  
  /// Check if input is thank you
  static bool _isThankYou(String input) {
    final thankWords = ['thank', 'thanks', 'appreciate', 'grateful'];
    return thankWords.any((word) => input.contains(word));
  }
  
  /// Check if input is name-related
  static bool _isNameRelated(String input) {
    final nameWords = ['name', 'call', 'who are you'];
    return nameWords.any((word) => input.contains(word));
  }
  
  /// Get animations for questions
  static Map<String, List<String>> _getQuestionAnimations(String input) {
    if (input.contains('name')) {
      return {
        'primary': ['thinking', 'pointing_self'],
        'secondary': ['speaking', 'gesture_explaining'],
        'duration': ['2000', '1500'], // milliseconds
      };
    }
    
    if (input.contains('how') || input.contains('what')) {
      return {
        'primary': ['thinking', 'gesture_thinking'],
        'secondary': ['speaking', 'gesture_explaining'],
        'duration': ['1800', '2000'],
      };
    }
    
    return {
      'primary': ['thinking', 'speaking'],
      'secondary': ['gesture_explaining'],
      'duration': ['1500', '1500'],
    };
  }
  
  /// Get animations for greetings
  static Map<String, List<String>> _getGreetingAnimations(String input) {
    return {
      'primary': ['wave', 'smile'],
      'secondary': ['nodding', 'gesture_welcome'],
      'duration': ['1200', '1000'],
    };
  }
  
  /// Get animations for thank you
  static Map<String, List<String>> _getThankYouAnimations(String input) {
    return {
      'primary': ['nodding', 'smile'],
      'secondary': ['gesture_thanks', 'bow_slight'],
      'duration': ['1000', '1200'],
    };
  }
  
  /// Get animations for name-related responses
  static Map<String, List<String>> _getNameRelatedAnimations(String input) {
    return {
      'primary': ['thinking', 'pointing_self'],
      'secondary': ['speaking', 'gesture_introduction'],
      'duration': ['1500', '2000'],
    };
  }
  
  /// Get default animations
  static Map<String, List<String>> _getDefaultAnimations(String input) {
    return {
      'primary': ['listening', 'nodding'],
      'secondary': ['gesture_acknowledge'],
      'duration': ['1000', '800'],
    };
  }
  
  /// Get emotion-based animations
  static List<String> getEmotionAnimations(String emotion) {
    switch (emotion.toLowerCase()) {
      case 'happy':
        return ['smile', 'gesture_positive', 'nodding'];
      case 'surprised':
        return ['surprised', 'gesture_wow', 'step_back'];
      case 'thinking':
        return ['thinking', 'gesture_thinking', 'look_away'];
      case 'confused':
        return ['confused', 'gesture_question', 'head_tilt'];
      default:
        return ['neutral', 'listening'];
    }
  }
  
  /// Get context-based animations
  static List<String> getContextAnimations(String context) {
    switch (context.toLowerCase()) {
      case 'introduction':
        return ['gesture_introduction', 'pointing_self', 'speaking'];
      case 'explanation':
        return ['gesture_explaining', 'pointing', 'speaking'];
      case 'agreement':
        return ['nodding', 'gesture_yes', 'smile'];
      case 'disagreement':
        return ['head_shake', 'gesture_no', 'gesture_thinking'];
      default:
        return ['listening', 'neutral'];
    }
  }
} 