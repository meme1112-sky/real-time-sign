/// Comprehensive Sign Language Gesture Library
/// Maps text to actual sign language gestures for accessibility
class SignLanguageGestureLibrary {
  
  /// English Sign Language (ASL) gestures
  static const Map<String, List<String>> englishSigns = {
    // Basic greetings
    'hello': ['wave_hand', 'smile', 'nod_head'],
    'hi': ['wave_hand', 'smile'],
    'good morning': ['good_sign', 'morning_sign', 'smile'],
    'thank you': ['thank_you_sign', 'nod_head', 'smile'],
    'please': ['please_sign', 'polite_gesture'],
    
    // Questions
    'what': ['what_sign', 'question_expression'],
    'how': ['how_sign', 'question_expression'],
    'why': ['why_sign', 'question_expression'],
    
    // Personal
    'name': ['name_sign', 'point_to_self'],
    'my name is': ['my_sign', 'name_sign', 'point_to_self'],
    'what is your name': ['what_sign', 'name_sign', 'point_to_other'],
    'how are you': ['how_sign', 'you_sign', 'question_expression'],
    
    // Numbers
    'one': ['one_finger'],
    'two': ['two_fingers'],
    'three': ['three_fingers'],
    
    // Colors
    'red': ['red_sign', 'point_to_red'],
    'blue': ['blue_sign', 'point_to_blue'],
    'green': ['green_sign', 'point_to_green'],
    
    // Family
    'mother': ['mother_sign'],
    'father': ['father_sign'],
    'family': ['family_sign'],
    
    // Emotions
    'happy': ['happy_sign', 'smile_big'],
    'sad': ['sad_sign', 'sad_expression'],
    'love': ['love_sign', 'heart_gesture'],
    
    // Actions
    'eat': ['eat_sign'],
    'drink': ['drink_sign'],
    'sleep': ['sleep_sign'],
    'work': ['work_sign'],
    'play': ['play_sign'],
  };
  
  /// Arabic Sign Language gestures
  static const Map<String, List<String>> arabicSigns = {
    // Basic greetings
    'مرحبا': ['wave_hand', 'smile', 'nod_head'],
    'أهلا': ['wave_hand', 'smile'],
    'صباح الخير': ['morning_sign', 'good_sign', 'smile'],
    'شكرا': ['thank_you_sign', 'nod_head', 'smile'],
    'عفوا': ['welcome_sign', 'open_arms'],
    
    // Questions
    'ما': ['what_sign', 'question_expression'],
    'كيف': ['how_sign', 'question_expression'],
    'لماذا': ['why_sign', 'question_expression'],
    
    // Personal
    'اسم': ['name_sign', 'point_to_self'],
    'اسمي': ['my_sign', 'name_sign', 'point_to_self'],
    'ما اسمك': ['what_sign', 'name_sign', 'point_to_other'],
    'كيف حالك': ['how_sign', 'you_sign', 'question_expression'],
    
    // Numbers
    'واحد': ['one_finger'],
    'اثنان': ['two_fingers'],
    'ثلاثة': ['three_fingers'],
    
    // Colors
    'أحمر': ['red_sign', 'point_to_red'],
    'أزرق': ['blue_sign', 'point_to_blue'],
    'أخضر': ['green_sign', 'point_to_green'],
    
    // Family
    'أم': ['mother_sign'],
    'أب': ['father_sign'],
    'عائلة': ['family_sign'],
    
    // Emotions
    'سعيد': ['happy_sign', 'smile_big'],
    'حزين': ['sad_sign', 'sad_expression'],
    'حب': ['love_sign', 'heart_gesture'],
    
    // Actions
    'أكل': ['eat_sign'],
    'شرب': ['drink_sign'],
    'نوم': ['sleep_sign'],
    'عمل': ['work_sign'],
    'لعب': ['play_sign'],
  };
  
  /// Get sign language gestures for text
  static List<String> getSignGestures(String text, String language) {
    final cleanText = text.toLowerCase().trim();
    
    if (language == 'ar') {
      // Check Arabic signs first
      for (final entry in arabicSigns.entries) {
        if (cleanText.contains(entry.key)) {
          return entry.value;
        }
      }
      
      // Fallback to English if no Arabic match
      for (final entry in englishSigns.entries) {
        if (cleanText.contains(entry.key)) {
          return entry.value;
        }
      }
    } else {
      // Check English signs
      for (final entry in englishSigns.entries) {
        if (cleanText.contains(entry.key)) {
          return entry.value;
        }
      }
    }
    
    // Default gestures if no specific match
    return ['neutral_expression', 'listening_gesture'];
  }
  
  /// Check if text has sign language support
  static bool hasSignLanguageSupport(String text, String language) {
    final cleanText = text.toLowerCase().trim();
    
    if (language == 'ar') {
      return arabicSigns.keys.any((key) => cleanText.contains(key)) ||
             englishSigns.keys.any((key) => cleanText.contains(key));
    } else {
      return englishSigns.keys.any((key) => cleanText.contains(key));
    }
  }
} 