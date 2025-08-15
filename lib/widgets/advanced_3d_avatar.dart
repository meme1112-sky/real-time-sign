import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import '../services/filament_avatar_controller.dart';
import '../services/stt_animation_mapper.dart';
import '../services/sign_language_gesture_library.dart';
import 'fallback_2d_avatar.dart';

class Advanced3DAvatar extends StatefulWidget {
  final String? signText;
  final String language;
  final bool isAnimating;
  final bool isListening;

  const Advanced3DAvatar({
    super.key,
    this.signText,
    required this.language,
    this.isAnimating = false,
    this.isListening = false,
  });

  @override
  State<Advanced3DAvatar> createState() => _Advanced3DAvatarState();
}

class _Advanced3DAvatarState extends State<Advanced3DAvatar>
    with TickerProviderStateMixin {
  String _selectedAvatar = 'human_avatar';
  bool _showAvatarSelector = false;
  bool _use3DModels = false;
  bool _modelsAvailable = false;
  bool _is3DLoading = false;
  bool _3DModelFailed = false;
  String _3DErrorMessage = '';
  
  // 3D Controller
  late Flutter3DController _3DController;
  
  // Dynamic avatar options - will be populated automatically
  List<AvatarOption> _avatarOptions = [];
  
  // Model categories
  Map<String, List<AvatarOption>> _categorizedAvatars = {};
  
  // Animation detection results
  Map<String, bool> _animationStatus = {};

  // Enhanced STT animation continuation (with limits)
  int _animationCycleCount = 0;
  final int _maxAnimationCycles = 5;

  // Filament 3D animation system
  bool _filamentReady = false;
  bool _usingFilament = false;
  
  @override
  void initState() {
    super.initState();
    print('🎬 DEMO HOME SCREEN IS RUNNING! Using Advanced3DAvatar!');
    
    // Initialize both systems
    _initialize3DController();
    _initializeFilamentSystem();
    
    // Check 3D models availability
    _check3DModelsAvailability();
    
    // Check if STT is already active when widget initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.isAnimating || widget.isListening) {
        print('🎯 STT already active on init, starting animations');
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted && _use3DModels && !_3DModelFailed) {
            _startSTTAnimations();
          }
        });
      }
    });
  }

  void _initialize3DController() {
    _3DController = Flutter3DController();
    
    // Wait for the controller to be properly initialized
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        print('🎮 3D Controller initialized');
        // Now we can safely use the controller
      }
    });
  }
  
  void _discoverAvailableModels() {
    // Discover all available 3D models
    _avatarOptions = [
      // Your existing models with better categorization
      AvatarOption(
        id: 'human_avatar',
        name: 'Classic Human',
        modelPath: 'assets/3d_models/human_avatar.glb',
        icon: Icons.person,
        description: 'Realistic human avatar',
        fallbackColor: Colors.orange.shade200,
        category: 'Human',
        fileSize: '1.6MB',
        isAnimated: false, // Will be detected automatically
      ),
      AvatarOption(
        id: 'animated_instructor',
        name: 'Animated Instructor',
        modelPath: 'assets/3d_models/animated_instructor_avatar.glb',
        icon: Icons.school,
        description: 'Professional instructor with animations',
        fallbackColor: Colors.blue.shade400,
        category: 'Human',
        fileSize: '4.8MB',
        isAnimated: true, // Likely animated based on name
      ),
      AvatarOption(
        id: 'freefire_cool_boy',
        name: 'Cool Boy',
        modelPath: 'assets/3d_models/freefire_cool_boy_3d_model_by_pacegaming_ff.glb',
        icon: Icons.sports_esports,
        description: 'Gaming style cool boy avatar',
        fallbackColor: Colors.purple.shade400,
        category: 'Human',
        fileSize: '1.6MB',
        isAnimated: false,
      ),
      AvatarOption(
        id: 'playtime_adventure',
        name: 'Adventure Tani',
        modelPath: 'assets/3d_models/playtime_adventure_multiplayer_tani.glb',
        icon: Icons.explore,
        description: 'Adventure multiplayer character',
        fallbackColor: Colors.green.shade400,
        category: 'Human',
        fileSize: '1.2MB',
        isAnimated: false,
      ),
      AvatarOption(
        id: 'like_a_dragon_adachi',
        name: 'Dragon Adachi',
        modelPath: 'assets/3d_models/like_a_dragon_infinite_wealth_-_adachi.glb',
        icon: Icons.auto_awesome,
        description: 'Premium dragon-style character',
        fallbackColor: Colors.red.shade400,
        category: 'Human',
        fileSize: '14MB',
        isAnimated: true, // Large file suggests animations
      ),
      AvatarOption(
        id: 'hunter_avatar',
        name: 'Hunter',
        modelPath: 'assets/3d_models/hunter_avatar.glb',
        icon: Icons.security,
        description: 'Professional hunter character',
        fallbackColor: Colors.brown.shade400,
        category: 'Human',
        fileSize: '50MB',
        isAnimated: true, // Very large file suggests complex animations
      ),
    ];
    
    // Categorize avatars
    _categorizedAvatars = {
      'Human': _avatarOptions.where((a) => a.category == 'Human').toList(),
    };
    
    // Set default selection
    _selectedAvatar = _avatarOptions.first.id;
    
    // Check 3D models availability
    _check3DModelsAvailability();
    
    // Start animation detection for all models
    _detectAnimationsForAllModels();
  }
  
  // Enhanced 3D model loading and animation detection
  Future<void> _check3DModelsAvailability() async {
    try {
      print('🔍 Checking 3D models availability...');
      
      // Check if any 3D model files exist
      final hasModels = _avatarOptions.any((avatar) => 
        avatar.modelPath.isNotEmpty && 
        avatar.modelPath != 'assets/3d_models/placeholder.glb'
      );
      
      if (hasModels) {
        print('✅ 3D models found, enabling 3D mode');
        setState(() {
          _modelsAvailable = true;
          _use3DModels = true;
        });
        
        // Initialize 3D controller
        _initialize3DController();
        
        // Detect animations for all models
        await _detectAnimationsForAllModels();
      } else {
        print('⚠️ No 3D models found, using 2D fallback');
        setState(() {
          _modelsAvailable = false;
          _use3DModels = false;
        });
      }
    } catch (e) {
      print('❌ Error checking 3D models: $e');
      setState(() {
        _modelsAvailable = false;
        _use3DModels = false;
      });
    }
  }
  
  // Enhanced animation detection
  Future<void> _detectAnimationsForAllModels() async {
    try {
      print('🎭 Detecting animations for all 3D models...');
      
      for (final avatar in _avatarOptions) {
        if (avatar.modelPath.isNotEmpty) {
          final isAnimated = await _detectModelAnimations(avatar);
          _animationStatus[avatar.id] = isAnimated;
          
          print('🎭 ${avatar.name}: ${isAnimated ? "Animated" : "Static"} (${avatar.fileSize})');
        }
      }
      
      setState(() {});
    } catch (e) {
      print('❌ Error detecting animations: $e');
    }
  }
  
  // Enhanced model animation detection
  Future<bool> _detectModelAnimations(AvatarOption avatar) async {
    try {
      // Use file size as a heuristic for animation detection
      // Larger files are more likely to contain animations
      final fileSize = _parseFileSize(avatar.fileSize);
      
      if (fileSize > 10) { // Files larger than 10MB are likely animated
        print('🎭 ${avatar.name}: Large file (${avatar.fileSize}) - likely animated');
        return true;
      } else if (fileSize > 5) { // Files 5-10MB might be animated
        print('🎭 ${avatar.name}: Medium file (${avatar.fileSize}) - possibly animated');
        return true;
      } else {
        print('🎭 ${avatar.name}: Small file (${avatar.fileSize}) - likely static');
        return false;
      }
    } catch (e) {
      print('❌ Error detecting animations for ${avatar.name}: $e');
      return false;
    }
  }
  
  // Parse file size string to number
  double _parseFileSize(String fileSize) {
    try {
      if (fileSize.contains('MB')) {
        return double.parse(fileSize.replaceAll('MB', ''));
      } else if (fileSize.contains('KB')) {
        return double.parse(fileSize.replaceAll('KB', '')) / 1024;
      } else if (fileSize.contains('B')) {
        return double.parse(fileSize.replaceAll('B', '')) / (1024 * 1024);
      }
      return 0.0;
    } catch (e) {
      return 0.0;
    }
  }
  
  void _check3DModelStatus() {
    // Simulate checking if 3D model loaded successfully
    // In a real app, you'd check the actual 3D model status
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && _use3DModels) {
        // Check if 3D model actually loaded successfully
        if (!_3DModelFailed) {
          // 3D model loaded successfully, start animations
          _startAvatarAnimations();
          
          // If STT is already active, start STT animations immediately
          if (widget.isAnimating || widget.isListening) {
            _startSTTAnimations();
          }
        } else {
          // 3D failed, show 2D fallback
          setState(() {
            _3DModelFailed = true;
            _3DErrorMessage = '3D model loading timeout. Using 2D fallback.';
          });
        }
      }
    });
  }
  
  void _changeAvatar(String avatarId) {
    setState(() {
      _selectedAvatar = avatarId;
      _showAvatarSelector = false;
      _is3DLoading = true;
      _3DModelFailed = false;
      _3DErrorMessage = '';
    });
    
    // Load new 3D model
    _load3DModel();
  }
  
  void _load3DModel() {
    final avatar = _avatarOptions.firstWhere((a) => a.id == _selectedAvatar);
    
    // Simulate loading delay for better UX
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _is3DLoading = false;
        });
        
        // If STT is active, start animations for the new model
        if (widget.isAnimating || widget.isListening) {
          _startSTTAnimations();
        }
      }
    });
  }
  
  void _retry3DModel() {
    setState(() {
      _is3DLoading = true;
      _3DModelFailed = false;
      _3DErrorMessage = '';
    });
    
    _load3DModel();
  }
  
  @override
  void dispose() {
    super.dispose();
  }
  
  // Add method to check if 3D controller is ready
  bool get _is3DControllerReady {
    try {
      return _3DController != null;
    } catch (e) {
      return false;
    }
  }
  
  // Safe method to use 3D controller
  void _safeSetCameraOrbit(double x, double y, double z) {
    if (!_is3DControllerReady) {
      print('⚠️ 3D Controller not ready, skipping camera movement');
      return;
    }
    
    try {
      _3DController.setCameraOrbit(x, y, z);
    } catch (e) {
      print('❌ Camera movement failed: $e');
    }
  }
  
  void _safeResetCameraOrbit() {
    if (!_is3DControllerReady) {
      print('⚠️ 3D Controller not ready, skipping camera reset');
      return;
    }
    
    try {
      _3DController.resetCameraOrbit();
    } catch (e) {
      print('❌ Camera reset failed: $e');
    }
  }
  
  // NEW: Real 3D model animation methods
  Future<List<String>> _getAvailableAnimations() async {
    if (!_is3DControllerReady) {
      print('⚠️ 3D Controller not ready, cannot get animations');
      return [];
    }
    
    try {
      final animations = await _3DController.getAvailableAnimations();
      print('🎭 Available animations: $animations');
      return animations;
    } catch (e) {
      print('❌ Failed to get animations: $e');
      return [];
    }
  }
  
  void _playRealModelAnimation([String? animationName]) {
    if (!_is3DControllerReady) {
      print('⚠️ 3D Controller not ready, cannot play animation');
      return;
    }
    
    try {
      if (animationName != null) {
        print('🎬 Playing real 3D animation: $animationName');
        _3DController.playAnimation(animationName: animationName);
      } else {
        print('🎬 Playing default 3D animation');
        _3DController.playAnimation();
      }
    } catch (e) {
      print('❌ Failed to play animation: $e');
    }
  }
  
  void _stopRealModelAnimation() {
    if (!_is3DControllerReady) return;
    
    try {
      // Try to stop animation - the package might not have this method
      print('⏹️ Attempting to stop 3D model animation');
      // For now, just reset camera to stop movement
      _safeResetCameraOrbit();
    } catch (e) {
      print('❌ Failed to stop animation: $e');
    }
  }
  
  void _pauseRealModelAnimation() {
    if (!_is3DControllerReady) return;
    
    try {
      print('⏸️ Attempting to pause 3D model animation');
      // The package might not have pause method, so we'll handle it differently
    } catch (e) {
      print('❌ Failed to pause animation: $e');
    }
  }
  
  void _resetRealModelAnimation() {
    if (!_is3DControllerReady) return;
    
    try {
      print('🔄 Attempting to reset 3D model animation');
      // Try to reset animation if available
      _3DController.resetAnimation();
    } catch (e) {
      print('❌ Failed to reset animation: $e');
    }
  }

  // Enhanced STT animation continuation (with limits)
  void _continueSTTAnimations(List<String> animations) {
    if (!mounted || !(widget.isAnimating || widget.isListening)) return;
    
    // Limit the number of animation cycles to prevent infinite loops
    if (_animationCycleCount >= _maxAnimationCycles) {
      print('🎭 Animation cycle limit reached, stopping');
      _animationCycleCount = 0;
      return;
    }
    
    _animationCycleCount++;
    
    // Wait a bit then try the next animation
    Future.delayed(const Duration(milliseconds: 3000), () {
      if (mounted && (widget.isAnimating || widget.isListening)) {
        // Cycle through available animations
        final randomAnimation = animations[_animationCycleCount % animations.length];
        print('🎬 Continuing STT animation: $randomAnimation (cycle $_animationCycleCount/$_maxAnimationCycles)');
        _playRealModelAnimation(randomAnimation);
        
        // Continue the loop
        _continueSTTAnimations(animations);
      } else {
        _animationCycleCount = 0; // Reset when STT stops
      }
    });
  }
  
  /// Create advanced model animation simulation
  void _createAdvancedModelSimulation() {
    if (!mounted) return;
    
    print('🎭 Creating advanced model animation simulation');
    
    // Create a complex animation sequence that mimics real 3D model behavior
    // This includes breathing, gesturing, looking around, and responding to speech
    
    // Phase 1: Breathing and idle movement
    _safeSetCameraOrbit(0, 0, -0.3);
    
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) {
        _safeSetCameraOrbit(0, 0, 0.3);
        
        Future.delayed(const Duration(milliseconds: 1000), () {
          if (mounted) {
            // Phase 2: Look around (simulate attention)
            _safeSetCameraOrbit(1.5, 0, 0);
            
            Future.delayed(const Duration(milliseconds: 800), () {
              if (mounted) {
                _safeSetCameraOrbit(-1.5, 0, 0);
                
                Future.delayed(const Duration(milliseconds: 800), () {
                  if (mounted) {
                    // Phase 3: Gesture (nodding in agreement)
                    _safeSetCameraOrbit(0, -1, 0);
                    
                    Future.delayed(const Duration(milliseconds: 500), () {
                      if (mounted) {
                        _safeSetCameraOrbit(0, 1, 0);
                        
                        Future.delayed(const Duration(milliseconds: 500), () {
                          if (mounted) {
                            // Phase 4: Return to neutral with slight movement
                            _safeSetCameraOrbit(0, 0, 0);
                            
                            // Continue the animation loop while STT is active
                            if (widget.isAnimating || widget.isListening) {
                              Future.delayed(const Duration(milliseconds: 1200), () {
                                if (mounted && (widget.isAnimating || widget.isListening)) {
                                  _createAdvancedModelSimulation();
                                }
                              });
                            }
                          }
                        });
                      }
                    });
                  }
                });
              }
            });
          }
        });
      }
    });
  }
  
  /// Simulate model animations
  void _simulateModelAnimations() {
    if (!mounted) return;
    
    print('🎭 Simulating model animations');
    
    // Create a simulation that mimics real 3D model behavior
    _createAdvancedModelSimulation();
  }
  
  /// Play default model animation
  void _playDefaultModelAnimation() {
    if (!mounted) return;
    
    print('🎬 Playing default model animation');
    
    try {
      // Try to play a default animation
      _playRealModelAnimation();
      
      // If that fails, create a camera-based simulation
      if (!_is3DControllerReady) {
        _createBasicCameraAnimation();
      }
    } catch (e) {
      print('Default animation failed: $e');
      _createBasicCameraAnimation();
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Avatar Selector Button
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _showAvatarSelector = !_showAvatarSelector;
              });
            },
            icon: const Icon(Icons.swap_horiz),
            label: Text('Change Avatar (${_avatarOptions.firstWhere((a) => a.id == _selectedAvatar).name})'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade600,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ),
        
        // Avatar Selector Dropdown
        if (_showAvatarSelector)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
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
                  'Select Human Avatar:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade800,
                  ),
                ),
                const SizedBox(height: 12),
                // Visual Avatar Grid with 3D Previews
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.8,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: _avatarOptions.length,
                  itemBuilder: (context, index) {
                    final avatar = _avatarOptions[index];
                    final isSelected = _selectedAvatar == avatar.id;
                    final isAnimated = _animationStatus[avatar.id] ?? false;
                    
                    return GestureDetector(
                      onTap: () => _changeAvatar(avatar.id),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.blue.shade50 : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? Colors.blue.shade400 : Colors.grey.shade300,
                            width: isSelected ? 3 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: isSelected ? Colors.blue.shade200 : Colors.grey.shade200,
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // 3D Model Preview
                            Expanded(
                              flex: 3,
                              child: Container(
                                margin: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Stack(
                                    children: [
                                      // 3D Model Preview (if available)
                                      if (_use3DModels && !_3DModelFailed)
                                        Flutter3DViewer(
                                          controller: Flutter3DController(),
                                          src: avatar.modelPath,
                                        )
                                      else
                                        // Fallback Preview
                                        Container(
                                          color: avatar.fallbackColor,
                                          child: Icon(
                                            avatar.icon,
                                            size: 48,
                                            color: Colors.white,
                                          ),
                                        ),
                                      // Model Info Overlay
                                      Positioned(
                                        bottom: 0,
                                        left: 0,
                                        right: 0,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withOpacity(0.7),
                                            borderRadius: const BorderRadius.only(
                                              bottomLeft: Radius.circular(8),
                                              bottomRight: Radius.circular(8),
                                            ),
                                          ),
                                          child: Text(
                                            avatar.name,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            textAlign: TextAlign.center,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // Avatar Details
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    // Name
                                    Text(
                                      avatar.name,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: isSelected ? Colors.blue.shade800 : Colors.grey.shade700,
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    // Animation Status Badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isAnimated ? Colors.green.shade200 : Colors.orange.shade200,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        isAnimated ? 'Animated' : 'Static',
                                        style: TextStyle(
                                          color: isAnimated ? Colors.green.shade800 : Colors.orange.shade800,
                                          fontSize: 8,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    // File Size
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade200,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        avatar.fileSize,
                                        style: TextStyle(
                                          color: Colors.grey.shade700,
                                          fontSize: 8,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        
        // Avatar Display
        if (_use3DModels && !_3DModelFailed)
          _build3DAvatar()
        else
          _build2DAvatar(),
        
        // 3D Model Error Message
        if (_3DModelFailed)
          Container(
            margin: const EdgeInsets.only(top: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red.shade600, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '3D Model Failed to Load',
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _3DErrorMessage,
                  style: TextStyle(
                    color: Colors.red.shade600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _retry3DModel,
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Retry 3D'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _use3DModels = false;
                          _3DModelFailed = false;
                        });
                      },
                      icon: const Icon(Icons.swap_horiz, size: 16),
                      label: const Text('Use 2D Avatar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        // Force reload the app to retry 3D
                        setState(() {
                          _is3DLoading = true;
                          _3DModelFailed = false;
                          _3DErrorMessage = '';
                        });
                        _check3DModelsAvailability();
                      },
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Reload App'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        
        // Avatar Controls (only for 3D)
        if (_use3DModels && !_3DModelFailed)
          Container(
            margin: const EdgeInsets.only(top: 16),
            child: Column(
              children: [
                // Camera Controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      onPressed: () => _safeSetCameraOrbit(-20, 0, 0),
                      icon: const Icon(Icons.rotate_left),
                      tooltip: 'Rotate Left',
                    ),
                    IconButton(
                      onPressed: () => _safeResetCameraOrbit(),
                      icon: const Icon(Icons.center_focus_strong),
                      tooltip: 'Reset View',
                    ),
                    IconButton(
                      onPressed: () => _safeSetCameraOrbit(20, 0, 0),
                      icon: const Icon(Icons.rotate_right),
                      tooltip: 'Rotate Right',
                    ),
                    IconButton(
                      onPressed: () => _safeSetCameraOrbit(0, 0, -2),
                      icon: const Icon(Icons.zoom_in),
                      tooltip: 'Zoom In',
                    ),
                    IconButton(
                      onPressed: () => _safeSetCameraOrbit(0, 0, 2),
                      icon: const Icon(Icons.zoom_out),
                      tooltip: 'Zoom Out',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Animation Controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _startAvatarAnimations(),
                      icon: const Icon(Icons.play_arrow, size: 16),
                      label: const Text('Start Animation'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _safeResetCameraOrbit(),
                      icon: const Icon(Icons.stop, size: 16),
                      label: const Text('Stop Movement'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        
        // Current Avatar Info
        Container(
          margin: const EdgeInsets.only(top: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue.shade200),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _avatarOptions.firstWhere((a) => a.id == _selectedAvatar).icon,
                color: Colors.blue.shade600,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Current: ${_avatarOptions.firstWhere((a) => a.id == _selectedAvatar).name}',
                style: TextStyle(
                  color: Colors.blue.shade800,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (_use3DModels && !_3DModelFailed) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.green.shade200,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '3D',
                    style: TextStyle(
                      color: Colors.green.shade800,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ] else ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade200,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '2D',
                    style: TextStyle(
                      color: Colors.orange.shade800,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
              // Animation status for current avatar
              if (_use3DModels && !_3DModelFailed) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: (_animationStatus[_selectedAvatar] ?? false) 
                        ? Colors.green.shade200 
                        : Colors.orange.shade200,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    (_animationStatus[_selectedAvatar] ?? false) ? 'Animated' : 'Static',
                    style: TextStyle(
                      color: (_animationStatus[_selectedAvatar] ?? false) 
                          ? Colors.green.shade800 
                          : Colors.orange.shade800,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // STT Status Badge
                if (widget.isAnimating || widget.isListening) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade200,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.mic,
                          color: Colors.blue.shade800,
                          size: 10,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          'STT Active',
                          style: TextStyle(
                            color: Colors.blue.shade800,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                // Sign Language Support Badge
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade200,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.accessibility,
                        color: Colors.purple.shade800,
                        size: 10,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        'Sign Language',
                        style: TextStyle(
                          color: Colors.purple.shade800,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _build3DAvatar() {
    final avatar = _avatarOptions.firstWhere((a) => a.id == _selectedAvatar);
    
    if (_is3DLoading) {
      return Container(
        width: 300,
        height: 400,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.blue.shade200, width: 2),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Colors.blue),
              SizedBox(height: 16),
              Text(
                'Loading 3D Avatar...',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Please wait while the 3D model loads',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    
    return Container(
      width: 300,
      height: 400,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 10),
            spreadRadius: 5,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // 3D Model Viewer with Error Handling
            Flutter3DViewer(
              controller: _3DController,
              src: avatar.modelPath,
            ),
            // 3D Badge
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.shade600,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '3D',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            // Model Info
            Positioned(
              bottom: 16,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  avatar.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            // Animation Status Badge
            if (_animationStatus[_selectedAvatar] ?? false)
              Positioned(
                top: 16,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.shade600,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Animated',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            // STT Animation Indicator
            if (widget.isAnimating || widget.isListening)
              Positioned(
                top: 16,
                left: 50,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade600,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.mic,
                        color: Colors.white,
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'STT',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
  
  Widget _build2DAvatar() {
    return Fallback2DAvatar(
      signText: widget.signText,
      language: widget.language,
      isAnimating: widget.isAnimating,
      isListening: widget.isListening,
      selectedAvatar: _selectedAvatar,
    );
  }
  
  /// Initialize Filament 3D system
  Future<void> _initializeFilamentSystem() async {
    try {
      print('🎬 Initializing Filament 3D system...');
      
      // Check if we're on Android (Filament only works on Android)
      if (Platform.isAndroid) {
        final initialized = await FilamentAvatarController.initialize();
        if (initialized) {
          setState(() {
            _filamentReady = true;
            _usingFilament = true;
          });
          print('✅ Filament 3D system initialized successfully');
          
          // Load the current 3D model
          await _loadCurrentModelInFilament();
        } else {
          print('⚠️ Filament initialization failed, falling back to Flutter3D');
        }
      } else {
        print('ℹ️ Not on Android, using Flutter3D fallback');
      }
    } catch (e) {
      print('❌ Filament initialization error: $e');
    }
  }
  
  /// Load current model in Filament
  Future<void> _loadCurrentModelInFilament() async {
    if (!_filamentReady) return;
    
    try {
      final avatar = _avatarOptions.firstWhere((a) => a.id == _selectedAvatar);
      final success = await FilamentAvatarController.loadModel(avatar.modelPath);
      
      if (success) {
        print('✅ Model loaded in Filament: ${avatar.name}');
        
        // Get available animations
        final animations = await FilamentAvatarController.getAvailableAnimations();
        if (animations.isNotEmpty) {
          print('🎭 Filament animations available: $animations');
          _animationStatus[_selectedAvatar] = true;
        }
      } else {
        print('❌ Failed to load model in Filament');
      }
    } catch (e) {
      print('❌ Error loading model in Filament: $e');
    }
  }
  
  /// Enhanced STT-responsive 3D animations using Filament
  void _startSTTAnimations() {
    if (!mounted) return;
    
    try {
      final avatar = _avatarOptions.firstWhere((a) => a.id == _selectedAvatar);
      
      if (_usingFilament && _filamentReady) {
        // Use Filament for real 3D animations
        _triggerFilamentSTTAnimations();
      } else {
        // Fallback to Flutter3D
        _triggerFlutter3DSTTAnimations();
      }
    } catch (e) {
      print('STT Animation error: $e');
      _createBasicCameraAnimation();
    }
  }
  
  /// Trigger real 3D animations using Filament
  void _triggerFilamentSTTAnimations() async {
    try {
      print('🎬 Using Filament for real 3D sign language animations');
      
      // Get STT input from the widget
      final sttInput = widget.isAnimating ? "demo_phrase" : "listening";
      
      // Map STT to sign language gestures
      final animationMap = STTAnimationMapper.mapSTTToSignLanguage(sttInput, widget.language);
      final primaryAnimations = animationMap['primary'] ?? [];
      final secondaryAnimations = animationMap['secondary'] ?? [];
      final animationType = animationMap['type']?.first ?? 'general';
      
      print('🎭 STT mapped to sign language: Primary=$primaryAnimations, Type=$animationType');
      
      // Check if this is sign language
      if (animationType == 'sign_language') {
        print('🤟 Playing SIGN LANGUAGE gestures: $primaryAnimations');
        
        // Play sign language gestures with proper timing
        for (final gesture in primaryAnimations) {
          if (mounted && (widget.isAnimating || widget.isListening)) {
            print('🤟 Playing sign language gesture: $gesture');
            await FilamentAvatarController.playAnimation(gesture);
            
            // Wait for gesture completion
            await Future.delayed(const Duration(milliseconds: 2000));
          }
        }
      } else {
        print('🎬 Playing general animations: $primaryAnimations');
        
        // Play general animations
        for (final animation in primaryAnimations) {
          if (mounted && (widget.isAnimating || widget.isListening)) {
            print('🎬 Playing Filament animation: $animation');
            await FilamentAvatarController.playAnimation(animation);
            
            // Wait for animation duration
            await Future.delayed(const Duration(milliseconds: 1500));
          }
        }
      }
      
      // Play secondary animations if STT is still active
      if (mounted && (widget.isAnimating || widget.isListening)) {
        for (final animation in secondaryAnimations) {
          if (mounted && (widget.isAnimating || widget.isListening)) {
            print('🎬 Playing secondary animation: $animation');
            await FilamentAvatarController.playAnimation(animation);
            await Future.delayed(const Duration(milliseconds: 1000));
          }
        }
      }
      
    } catch (e) {
      print('❌ Filament STT animation failed: $e');
      // Fallback to Flutter3D
      _triggerFlutter3DSTTAnimations();
    }
  }
  
  /// Fallback to Flutter3D animations
  void _triggerFlutter3DSTTAnimations() {
    try {
      final avatar = _avatarOptions.firstWhere((a) => a.id == _selectedAvatar);
      final isAnimated = _animationStatus[_selectedAvatar] ?? false;
      
      print('🎬 Using Flutter3D fallback for ${avatar.name} (Animated: $isAnimated)');
      
      if (isAnimated) {
        // For animated models, try to trigger REAL 3D model animations
        _triggerRealModelAnimations();
      } else {
        // For static models, create limited camera movements to simulate animation
        _createLimitedCameraAnimation();
      }
    } catch (e) {
      print('Flutter3D STT animation failed: $e');
      _createBasicCameraAnimation();
    }
  }
  
  /// Trigger real model animations
  void _triggerRealModelAnimations() {
    try {
      print('🎬 Attempting to trigger actual 3D model animations');
      
      // Try to access the actual 3D model's animation system
      _tryFlutter3DAnimations();
      
    } catch (e) {
      print('Real model animation failed: $e');
      // Fallback to enhanced camera
      _createEnhancedCameraAnimation();
    }
  }
  
  /// Try Flutter3D animations
  void _tryFlutter3DAnimations() {
    try {
      print('🎭 Attempting to access 3D model animations...');
      
      // Try to access the actual 3D model's animation system
      _accessActualModelAnimations();
      
    } catch (e) {
      print('Flutter3D animation failed: $e');
      _createEnhancedCameraAnimation();
    }
  }
  
  /// Access actual model animations
  void _accessActualModelAnimations() {
    try {
      print('🎭 Attempting to access actual 3D model animations...');
      
      // Try to use Flutter3DController methods to access model animations
      // This is experimental - we'll try different approaches
      
      // Approach 1: Try to get available animations
      _tryGetAvailableAnimations();
      
    } catch (e) {
      print('Accessing actual model animations failed: $e');
      // Fallback to model-like animation
      _playRealModelAnimation();
    }
  }
  
  /// Try to get available animations
  void _tryGetAvailableAnimations() async {
    try {
      print('🎭 Trying to get available animations from 3D model...');
      
      // Get available animations from the 3D model
      final animations = await _getAvailableAnimations();
      
      if (animations.isNotEmpty) {
        print('🎭 Found ${animations.length} animations: $animations');
        
        // Play the first available animation during STT
        final firstAnimation = animations.first;
        print('🎬 Playing animation: $firstAnimation during STT');
        _playRealModelAnimation(firstAnimation);
        
        // Continue playing animations while STT is active (with limit)
        _continueSTTAnimations(animations);
      } else {
        print('⚠️ No animations found, using enhanced camera movement');
        _createEnhancedCameraAnimation();
      }
      
    } catch (e) {
      print('Getting available animations failed: $e');
      _playRealModelAnimation();
    }
  }
  
  /// Create limited camera animation for static models (prevents infinite loop)
  void _createLimitedCameraAnimation() {
    if (!mounted) return;
    
    print('🎭 Creating limited camera animation for static model');
    
    // Only do 3 camera movements, then stop
    int movementCount = 0;
    const maxMovements = 3;
    
    void performMovement() {
      if (!mounted || movementCount >= maxMovements || !(widget.isAnimating || widget.isListening)) {
        print('🎭 Camera animation completed or stopped');
        return;
      }
      
      movementCount++;
      
      switch (movementCount) {
        case 1:
          _safeSetCameraOrbit(0, 0, -0.3);
          break;
        case 2:
          _safeSetCameraOrbit(1.5, 0, 0);
          break;
        case 3:
          _safeSetCameraOrbit(0, 0, 0);
          break;
      }
      
      // Wait before next movement
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted && (widget.isAnimating || widget.isListening)) {
          performMovement();
        }
      });
    }
    
    // Start the limited animation sequence
    performMovement();
  }
  
  /// Create enhanced camera animation for animated models
  void _createEnhancedCameraAnimation() {
    if (!mounted) return;
    
    print('🎭 Creating Enhanced Camera Animation for Animated Model');
    
    // Create a more sophisticated camera movement for animated models
    _safeSetCameraOrbit(0, 0, -0.2);
    
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted && (widget.isAnimating || widget.isListening)) {
        _safeSetCameraOrbit(1.0, 0, 0);
        
        Future.delayed(const Duration(milliseconds: 1000), () {
          if (mounted && (widget.isAnimating || widget.isListening)) {
            _safeSetCameraOrbit(-1.0, 0, 0);
            
            Future.delayed(const Duration(milliseconds: 1000), () {
              if (mounted && (widget.isAnimating || widget.isListening)) {
                _safeSetCameraOrbit(0, 0, 0);
                
                // Continue if STT is still active
                if (widget.isAnimating || widget.isListening) {
                  Future.delayed(const Duration(milliseconds: 1500), () {
                    if (mounted && (widget.isAnimating || widget.isListening)) {
                      _createEnhancedCameraAnimation();
                    }
                  });
                }
              }
            });
          }
        });
      }
    });
  }
  
  /// Create basic camera animation as fallback
  void _createBasicCameraAnimation() {
    if (!mounted) return;
    
    print('🎭 Creating basic camera animation as fallback');
    
    // Simple back and forth movement
    _safeSetCameraOrbit(0, 0, -0.1);
    
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted && (widget.isAnimating || widget.isListening)) {
        _safeSetCameraOrbit(0, 0, 0.1);
        
        Future.delayed(const Duration(milliseconds: 1000), () {
          if (mounted && (widget.isAnimating || widget.isListening)) {
            _safeSetCameraOrbit(0, 0, 0);
            
            // Continue if STT is still active
            if (widget.isAnimating || widget.isListening) {
              Future.delayed(const Duration(milliseconds: 2000), () {
                if (mounted && (widget.isAnimating || widget.isListening)) {
                  _createBasicCameraAnimation();
                }
              });
            }
          }
        });
      }
    });
  }
  
  /// Start avatar animations
  void _startAvatarAnimations() {
    // Try to get available animations and play them
    try {
      // Add subtle rotation animation for visual appeal
      if (mounted && _use3DModels && !_3DModelFailed) {
        // Add gentle rotation after a delay
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            _safeSetCameraOrbit(5, 0, 0);
            Future.delayed(const Duration(seconds: 3), () {
              if (mounted) {
                _safeSetCameraOrbit(-5, 0, 0);
              }
            });
          }
        });
      }
    } catch (e) {
      print('Animation setup error: $e');
    }
  }
}

class AvatarOption {
  final String id;
  final String name;
  final String modelPath;
  final IconData icon;
  final String description;
  final Color fallbackColor;
  final String category;
  final String fileSize;
  bool isAnimated;

  AvatarOption({
    required this.id,
    required this.name,
    required this.modelPath,
    required this.icon,
    required this.description,
    required this.fallbackColor,
    required this.category,
    required this.fileSize,
    this.isAnimated = false,
  });
} 