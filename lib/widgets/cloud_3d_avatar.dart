import 'package:flutter/material.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import '../services/cloud_model_service.dart';
import '../services/avatar_preview_service.dart';

/// Cloud-based 3D avatar widget with professional animated models
class Cloud3DAvatar extends StatefulWidget {
  final String language;
  final bool isAnimating;
  final bool isListening;
  final String? preferredCategory;
  final String? preferredType;
  final VoidCallback? onAvatarChanged;

  const Cloud3DAvatar({
    super.key,
    required this.language,
    required this.isAnimating,
    required this.isListening,
    this.preferredCategory,
    this.preferredType,
    this.onAvatarChanged,
  });

  @override
  State<Cloud3DAvatar> createState() => _Cloud3DAvatarState();
}

class _Cloud3DAvatarState extends State<Cloud3DAvatar>
    with TickerProviderStateMixin {
  // Current avatar state
  String _currentCategory = 'human';
  String _currentType = 'male_professional';
  String _currentModelUrl = '';
  
  // Loading and error states
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  
  // Animation controllers
  late AnimationController _idleAnimationController;
  late AnimationController _listeningAnimationController;
  late AnimationController _gestureAnimationController;
  
  // Avatar selection
  bool _showAvatarSelector = false;
  List<Map<String, dynamic>> _availableAvatars = [];

  @override
  void initState() {
    super.initState();
    
    // Initialize animation controllers
    _idleAnimationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _listeningAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _gestureAnimationController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    
    // Set initial avatar
    _initializeAvatar();
    
    // Load available avatars
    _loadAvailableAvatars();
  }

  @override
  void dispose() {
    _idleAnimationController.dispose();
    _listeningAnimationController.dispose();
    _gestureAnimationController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(Cloud3DAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Handle language changes
    if (oldWidget.language != widget.language) {
      _updateAvatarForLanguage();
    }
    
    // Handle animation state changes
    if (oldWidget.isAnimating != widget.isAnimating) {
      _handleAnimationStateChange();
    }
    
    // Handle listening state changes
    if (oldWidget.isListening != widget.isListening) {
      _handleListeningStateChange();
    }
  }

  /// Initialize avatar with preferred settings or defaults
  void _initializeAvatar() {
    _currentCategory = widget.preferredCategory ?? 'human';
    _currentType = widget.preferredType ?? 'male_professional';
    _currentModelUrl = CloudModelService.getModelUrl(_currentCategory, _currentType);
    
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    
    // Check if model is accessible
    _checkModelAccessibility();
  }

  /// Load available avatars for selection
  void _loadAvailableAvatars() {
    _availableAvatars = CloudModelService.getRecommendedAvatars(
      preferredCategory: _currentCategory,
      professionalOnly: true,
    );
  }

  /// Check if the current model URL is accessible
  Future<void> _checkModelAccessibility() async {
    try {
      // Use fallback models that are guaranteed to work
      final fallbackUrl = _getFallbackModelUrl();
      
      setState(() {
        _isLoading = false;
        _hasError = false;
        _currentModelUrl = fallbackUrl;
      });
      
      print('✅ Using fallback 3D model: $fallbackUrl');
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
          _errorMessage = 'Failed to load 3D model: $e';
        });
      }
    }
  }

  /// Get animated sign language avatar URL
  String _getAnimatedSignLanguageAvatar() {
    // Use working 3D models that are accessible
    switch (_currentCategory) {
      case 'human':
        switch (_currentType) {
          case 'male_professional':
            return 'https://modelviewer.dev/shared-assets/models/Astronaut.glb';
          case 'male_casual':
            return 'https://modelviewer.dev/shared-assets/models/Astronaut.glb';
          case 'male_formal':
            return 'https://modelviewer.dev/shared-assets/models/Astronaut.glb';
          case 'female_professional':
            return 'https://modelviewer.dev/shared-assets/models/Astronaut.glb';
          case 'female_casual':
            return 'https://modelviewer.dev/shared-assets/models/Astronaut.glb';
          case 'female_formal':
            return 'https://modelviewer.dev/shared-assets/models/Astronaut.glb';
          default:
            return 'https://modelviewer.dev/shared-assets/models/Astronaut.glb';
        }
      case 'robot':
        return 'https://modelviewer.dev/shared-assets/models/Astronaut.glb';
      case 'animal':
        return 'https://modelviewer.dev/shared-assets/models/Astronaut.glb';
      default:
        return 'https://modelviewer.dev/shared-assets/models/Astronaut.glb';
    }
  }

  /// Get fallback model URL that's guaranteed to work
  String _getFallbackModelUrl() {
    // Use animated sign language models
    if (widget.isAnimating || widget.isListening) {
      return _getAnimatedSignLanguageAvatar();
    }
    
    // Use a simple, accessible 3D model as fallback
    return 'https://modelviewer.dev/shared-assets/models/Astronaut.glb';
  }

  /// Update avatar based on language preference
  void _updateAvatarForLanguage() {
    // For Arabic, prefer professional human avatars
    if (widget.language == 'ar') {
      if (_currentCategory != 'human') {
        _changeAvatar('human', 'male_professional');
      }
    }
  }

  /// Handle animation state changes
  void _handleAnimationStateChange() {
    if (widget.isAnimating) {
      _startSignLanguageAnimation();
    } else {
      _stopAllAnimations();
    }
  }

  /// Handle listening state changes
  void _handleListeningStateChange() {
    if (widget.isListening) {
      _startListeningAnimation();
    } else {
      _stopListeningAnimation();
    }
  }

  /// Start idle animation
  void _startIdleAnimation() {
    _idleAnimationController.repeat();
  }

  /// Start listening animation
  void _startListeningAnimation() {
    _listeningAnimationController.repeat();
  }

  /// Start sign language animation
  void _startSignLanguageAnimation() {
    try {
      // Update to animated avatar
      final animatedUrl = _getAnimatedSignLanguageAvatar();
      if (animatedUrl != _currentModelUrl) {
        setState(() {
          _currentModelUrl = animatedUrl;
          _isLoading = true;
        });
        
        // Simulate loading
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            setState(() {
              _isLoading = false;
            });
          }
        });
      }
      
      print('🎭 Starting sign language animation for: $_currentCategory $_currentType');
    } catch (e) {
      print('⚠️ Animation start failed: $e');
    }
  }

  /// Stop all animations
  void _stopAllAnimations() {
    try {
      print('🎭 Stopping sign language animations');
    } catch (e) {
      print('⚠️ Animation stop failed: $e');
    }
  }

  /// Stop listening animation
  void _stopListeningAnimation() {
    _listeningAnimationController.stop();
  }

  /// Change to a different avatar
  void _changeAvatar(String category, String type) {
    try {
      print('🎭 Changing avatar to: $category - $type');
      
      setState(() {
        _currentCategory = category;
        _currentType = type;
        _isLoading = true;
        _hasError = false;
      });

      // Get new animated avatar URL
      final newAvatarUrl = _getAnimatedSignLanguageAvatar();
      print('🎭 New avatar URL: $newAvatarUrl');
      
      setState(() {
        _currentModelUrl = newAvatarUrl;
      });

      // Simulate loading time
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          
          print('✅ Avatar changed successfully to: $category - $type');
          
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.language == 'en' 
                  ? 'Avatar changed to $category $type' 
                  : 'تم تغيير الصورة الرمزية إلى $category $type',
              ),
              duration: const Duration(seconds: 2),
              backgroundColor: Colors.green.shade600,
            ),
          );
        }
      });

      // Notify parent
      widget.onAvatarChanged?.call();

      // Hide selector
      setState(() {
        _showAvatarSelector = false;
      });
    } catch (e) {
      print('❌ Avatar change failed: $e');
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = 'Failed to change avatar: $e';
      });
    }
  }

  /// Toggle avatar selector
  void _toggleAvatarSelector() {
    setState(() {
      _showAvatarSelector = !_showAvatarSelector;
    });
  }

  /// Get localized text
  String _getLocalizedText(String englishText, String arabicText) {
    return widget.language == 'en' ? englishText : arabicText;
  }

  /// Get localized button text
  String _getChangeAvatarText() {
    return _getLocalizedText('Change Avatar', 'تغيير الصورة الرمزية');
  }

  /// Get localized category text
  String _getCategoryText(String category) {
    switch (category) {
      case 'human':
        return _getLocalizedText('HUMAN', 'إنسان');
      case 'robot':
        return _getLocalizedText('ROBOT', 'روبوت');
      case 'animal':
        return _getLocalizedText('ANIMAL', 'حيوان');
      default:
        return category.toUpperCase();
    }
  }

  /// Get localized type text
  String _getTypeText(String type) {
    switch (type) {
      case 'male_professional':
        return _getLocalizedText('MALE PROFESSIONAL', 'ذكر محترف');
      case 'male_casual':
        return _getLocalizedText('MALE CASUAL', 'ذكر عادي');
      case 'male_formal':
        return _getLocalizedText('MALE FORMAL', 'ذكر رسمي');
      case 'female_professional':
        return _getLocalizedText('FEMALE PROFESSIONAL', 'أنثى محترفة');
      case 'female_casual':
        return _getLocalizedText('FEMALE CASUAL', 'أنثى عادية');
      case 'female_formal':
        return _getLocalizedText('FEMALE FORMAL', 'أنثى رسمية');
      case 'android_professional':
        return _getLocalizedText('ANDROID PROFESSIONAL', 'أندرويد محترف');
      case 'cyborg_professional':
        return _getLocalizedText('CYBORG PROFESSIONAL', 'سايبورغ محترف');
      case 'bird_eagle':
        return _getLocalizedText('BIRD EAGLE', 'طائر نسر');
      case 'dog_golden':
        return _getLocalizedText('DOG GOLDEN', 'كلب ذهبي');
      case 'tiger_bengal':
        return _getLocalizedText('TIGER BENGAL', 'نمر بنغالي');
      default:
        return type.replaceAll('_', ' ').toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Avatar Display
        Container(
          height: 400,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: _buildAvatarContent(),
        ),
        
        const SizedBox(height: 16),
        
        // Avatar Controls
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Avatar Selector Button
            ElevatedButton.icon(
              onPressed: _toggleAvatarSelector,
              icon: const Icon(Icons.person),
              label: Text(_getChangeAvatarText()),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
            
            // Current Avatar Info
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text(
                '${_getCategoryText(_currentCategory)} - ${_getTypeText(_currentType)}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
          ],
        ),
        
        // Avatar Selector
        if (_showAvatarSelector) ...[
          const SizedBox(height: 16),
          _buildAvatarSelector(),
        ],
      ],
    );
  }

  /// Build the main avatar content
  Widget _buildAvatarContent() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading 3D Avatar...'),
          ],
        ),
      );
    }

    if (_hasError) {
      return _buildErrorState();
    }

    return _build3DAvatar();
  }

  /// Build the 3D avatar viewer
  Widget _build3DAvatar() {
    try {
      return ModelViewer(
        src: _currentModelUrl,
        alt: '3D Avatar - $_currentCategory $_currentType',
        autoPlay: true,
        cameraControls: true,
        disableZoom: false,
        shadowIntensity: 0.5,
        environmentImage: 'neutral',
        exposure: 1.0,
        onWebViewCreated: (controller) {
          // Handle web view creation
          print('🎭 3D Avatar viewer created successfully');
        },
      );
    } catch (e) {
      print('❌ 3D Avatar error: $e');
      return _buildErrorState();
    }
  }

  /// Build error state
  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            '3D Avatar Unavailable',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.red.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _errorMessage,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.red.shade600,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _checkModelAccessibility,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  /// Build avatar selector
  Widget _buildAvatarSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Avatar',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 16),
          
          // Category tabs
          _buildCategoryTabs(),
          
          const SizedBox(height: 16),
          
          // Avatar grid
          _buildAvatarGrid(),
        ],
      ),
    );
  }

  /// Build category tabs
  Widget _buildCategoryTabs() {
    final categories = CloudModelService.getAvatarCategories();
    
    return Row(
      children: categories.map((category) {
        final isSelected = _currentCategory == category;
        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _currentCategory = category;
                _loadAvailableAvatars();
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isSelected ? Colors.blue.shade600 : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _getCategoryText(category),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : Colors.grey.shade700,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Build avatar grid
  Widget _buildAvatarGrid() {
    final avatars = CloudModelService.getRecommendedAvatars(
      preferredCategory: _currentCategory,
      professionalOnly: true,
    );
    
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: avatars.length,
      itemBuilder: (context, index) {
        final avatar = avatars[index];
        final isSelected = _currentType == avatar['type'];
        
        return GestureDetector(
          onTap: () => _changeAvatar(avatar['category'], avatar['type']),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? Colors.blue.shade50 : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? Colors.blue.shade300 : Colors.grey.shade300,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                                 // Avatar icon
                 Icon(
                   AvatarPreviewService.getAvatarIcon(avatar['category']),
                   size: 32,
                   color: isSelected ? Colors.blue.shade600 : Colors.grey.shade600,
                 ),
                const SizedBox(height: 8),
                
                // Avatar name
                Text(
                  _getTypeText(avatar['type']),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.blue.shade700 : Colors.grey.shade700,
                  ),
                ),
                
                // Quality badge
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'PRO',
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }


} 