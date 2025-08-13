import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/tts_service.dart';
import '../services/sign_mapping.dart';

class SignInputPlaceholder extends StatefulWidget {
  const SignInputPlaceholder({super.key});

  @override
  State<SignInputPlaceholder> createState() => _SignInputPlaceholderState();
}

class _SignInputPlaceholderState extends State<SignInputPlaceholder> 
    with TickerProviderStateMixin {
  final TTSService _ttsService = TTSService();
  
  String _currentLanguage = 'en';
  String _lastSpokenPhrase = '';
  bool _isSpeaking = false;
  List<Map<String, dynamic>> _samplePhrases = [];
  List<String> _availableCategories = [];
  String _selectedCategory = 'all';
  
  late AnimationController _pulseController;
  late AnimationController _fadeController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _initializeServices();
    _initializeAnimations();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _initializeServices() async {
    await _ttsService.initialize();
    await SignMappingService.initialize();
    
    if (mounted) {
      setState(() {
        _availableCategories = SignMappingService.getAvailableCategories();
        _loadSamplePhrases();
      });
    }
  }

  void _initializeAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));
  }

  void _loadSamplePhrases() {
    if (_selectedCategory == 'all') {
      _samplePhrases = SignMappingService.searchSigns('');
    } else {
      _samplePhrases = SignMappingService.getSignsByCategory(_selectedCategory);
    }
    
    // Limit to 20 phrases for display
    if (_samplePhrases.length > 20) {
      _samplePhrases = _samplePhrases.take(20).toList();
    }
  }

  Future<void> _simulateSignInput() async {
    if (_samplePhrases.isEmpty) return;
    
    final randomIndex = DateTime.now().millisecondsSinceEpoch % _samplePhrases.length;
    final selectedPhrase = _samplePhrases[randomIndex];
    
    setState(() {
      _lastSpokenPhrase = selectedPhrase[_currentLanguage == 'en' ? 'en' : 'ar'];
      _isSpeaking = true;
    });
    
    _pulseController.repeat(reverse: true);
    
    try {
      await _ttsService.speak(_lastSpokenPhrase);
      
      if (mounted) {
        setState(() {
          _isSpeaking = false;
        });
        _pulseController.stop();
        _pulseController.reset();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSpeaking = false;
        });
        _pulseController.stop();
        _pulseController.reset();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('TTS Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _toggleLanguage() async {
    final newLanguage = _currentLanguage == 'en' ? 'ar' : 'en';
    
    try {
      // Switch language in TTS service
      final success = await _ttsService.setLanguage(newLanguage);
      
      if (success) {
        setState(() {
          _currentLanguage = newLanguage;
        });
        
        // Clear last spoken phrase when switching languages
        _lastSpokenPhrase = '';
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Language switched to ${newLanguage == 'en' ? 'English' : 'العربية'}',
              textAlign: TextAlign.center,
            ),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Failed to switch language. Please try again.',
              textAlign: TextAlign.center,
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error switching language: $e',
            textAlign: TextAlign.center,
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _changeCategory(String category) {
    setState(() {
      _selectedCategory = category;
      _loadSamplePhrases();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = _currentLanguage == 'ar';
    final textDirection = isRTL ? TextDirection.rtl : TextDirection.ltr;
    
    return Directionality(
      textDirection: textDirection,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          title: Text(
            'Sign Input Simulation',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.language),
              onPressed: _toggleLanguage,
              tooltip: 'Toggle Language',
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Header Section
                _buildHeaderSection(),
                const SizedBox(height: 20),
                
                // Category Selector
                _buildCategorySelector(),
                const SizedBox(height: 20),
                
                // Simulate Button
                _buildSimulateButton(),
                const SizedBox(height: 20),
                
                // Last Spoken Phrase
                if (_lastSpokenPhrase.isNotEmpty) ...[
                  _buildLastSpokenSection(),
                  const SizedBox(height: 20),
                ],
                
                // Sample Phrases
                Expanded(
                  child: _buildSamplePhrasesList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primaryContainer,
            Theme.of(context).colorScheme.secondaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.psychology,
            size: 48,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            _currentLanguage == 'en' 
                ? 'Placeholder: ML Sign Recognition' 
                : 'مؤقت: التعرف على الإشارات بالذكاء الاصطناعي',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            _currentLanguage == 'en'
                ? 'Will be added in Phase 2'
                : 'سيتم إضافته في المرحلة الثانية',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onPrimaryContainer.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _currentLanguage == 'en' ? 'Current Language: English' : 'اللغة الحالية: العربية',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.category,
                color: Theme.of(context).primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Sign Categories',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildCategoryChip('all', 'All'),
              ..._availableCategories.map((category) => 
                _buildCategoryChip(category, _formatCategoryName(category))
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String category, String displayName) {
    final isSelected = _selectedCategory == category;
    return FilterChip(
      label: Text(displayName),
      selected: isSelected,
      onSelected: (selected) => _changeCategory(category),
      backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
      selectedColor: Theme.of(context).colorScheme.primaryContainer,
      labelStyle: TextStyle(
        color: isSelected 
            ? Theme.of(context).colorScheme.onPrimaryContainer
            : Theme.of(context).colorScheme.onSurfaceVariant,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  String _formatCategoryName(String category) {
    return category.split('_').map((word) => 
      word[0].toUpperCase() + word.substring(1)
    ).join(' ');
  }

  Widget _buildSimulateButton() {
    return Container(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSpeaking ? null : _simulateSignInput,
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
          shadowColor: Theme.of(context).colorScheme.primary.withOpacity(0.3),
        ),
        child: AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _isSpeaking ? _pulseAnimation.value : 1.0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _isSpeaking ? Icons.volume_up : Icons.play_arrow,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _isSpeaking 
                        ? (_currentLanguage == 'en' ? 'Speaking...' : 'يتحدث...')
                        : (_currentLanguage == 'en' ? 'Simulate Sign Input' : 'محاكاة إدخال الإشارة'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLastSpokenSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.record_voice_over,
                color: Theme.of(context).colorScheme.secondary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                _currentLanguage == 'en' ? 'Last Spoken Phrase' : 'آخر عبارة تم نطقها',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
              ),
            ),
            child: Text(
              _lastSpokenPhrase,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSamplePhrasesList() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.list,
                color: Theme.of(context).primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                _currentLanguage == 'en' ? 'Sample Phrases' : 'عبارات نموذجية',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '${_samplePhrases.length} phrases',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: _samplePhrases.length,
              itemBuilder: (context, index) {
                final phrase = _samplePhrases[index];
                return _buildPhraseCard(phrase, index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhraseCard(Map<String, dynamic> phrase, int index) {
    final isRTL = _currentLanguage == 'ar';
    final displayText = phrase[_currentLanguage == 'en' ? 'en' : 'ar'] ?? phrase['key'];
    final category = phrase['category'] ?? 'unknown';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ),
        title: Text(
          displayText,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
        ),
        subtitle: Text(
          _formatCategoryName(category),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        onTap: () {
          // Could be used to preview the sign or add to favorites
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Selected: $displayText'),
              duration: const Duration(seconds: 1),
            ),
          );
        },
      ),
    );
  }
} 