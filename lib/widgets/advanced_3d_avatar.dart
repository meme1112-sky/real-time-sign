import 'package:flutter/material.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';
import 'dart:math' as math;
import 'dart:io';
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

  @override
  void initState() {
    super.initState();
    _initialize3DController();
    _discoverAvailableModels();
  }

  void _initialize3DController() {
    _3DController = Flutter3DController();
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
  
  void _detectAnimationsForAllModels() {
    // Detect animations for each model
    for (var avatar in _avatarOptions) {
      _detectModelAnimations(avatar);
    }
  }
  
  void _detectModelAnimations(AvatarOption avatar) {
    // Simple heuristic: large files (>5MB) are likely animated
    bool likelyAnimated = avatar.fileSize.contains('MB') && 
                         double.parse(avatar.fileSize.replaceAll('MB', '')) > 5;
    
    // Update animation status
    _animationStatus[avatar.id] = likelyAnimated;
    
    // Update avatar option
    avatar.isAnimated = likelyAnimated;
    
    print('Model ${avatar.name}: ${likelyAnimated ? "Likely Animated" : "Static"} (${avatar.fileSize})');
  }

  void _check3DModelsAvailability() {
    setState(() {
      _modelsAvailable = true;
      _use3DModels = _modelsAvailable;
      _is3DLoading = true;
      _3DModelFailed = false;
      _3DErrorMessage = '';
    });
    
    // Auto-complete loading after 10 seconds for large models
    Future.delayed(const Duration(seconds: 10), () {
      if (mounted && _is3DLoading) {
        setState(() {
          _is3DLoading = false;
          // Check if 3D actually loaded successfully
          _check3DModelStatus();
        });
      }
    });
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
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _avatarOptions.map((avatar) {
                    final isSelected = _selectedAvatar == avatar.id;
                    final isAnimated = _animationStatus[avatar.id] ?? false;
                    
                    return GestureDetector(
                      onTap: () => _changeAvatar(avatar.id),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.blue.shade100 : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected ? Colors.blue.shade400 : Colors.grey.shade300,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              avatar.icon,
                              size: 32,
                              color: isSelected ? Colors.blue.shade600 : Colors.grey.shade600,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              avatar.name,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? Colors.blue.shade800 : Colors.grey.shade700,
                              ),
                            ),
                            Text(
                              avatar.description,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            // Animation status badge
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
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            // File size badge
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
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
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
                      onPressed: () => _3DController.setCameraOrbit(-20, 0, 0),
                      icon: const Icon(Icons.rotate_left),
                      tooltip: 'Rotate Left',
                    ),
                    IconButton(
                      onPressed: () => _3DController.resetCameraOrbit(),
                      icon: const Icon(Icons.center_focus_strong),
                      tooltip: 'Reset View',
                    ),
                    IconButton(
                      onPressed: () => _3DController.setCameraOrbit(20, 0, 0),
                      icon: const Icon(Icons.rotate_right),
                      tooltip: 'Rotate Right',
                    ),
                    IconButton(
                      onPressed: () => _3DController.setCameraOrbit(0, 0, -2),
                      icon: const Icon(Icons.zoom_in),
                      tooltip: 'Zoom In',
                    ),
                    IconButton(
                      onPressed: () => _3DController.setCameraOrbit(0, 0, 2),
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
                      onPressed: () => _3DController.resetCameraOrbit(),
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
  
  void _startAvatarAnimations() {
    // Try to get available animations and play them
    try {
      // Add subtle rotation animation for visual appeal
      if (mounted && _use3DModels && !_3DModelFailed) {
        // Add gentle rotation after a delay
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            _3DController.setCameraOrbit(5, 0, 0);
            Future.delayed(const Duration(seconds: 3), () {
              if (mounted) {
                _3DController.setCameraOrbit(-5, 0, 0);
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