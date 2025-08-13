import 'package:flutter/material.dart';
import 'dart:math' as math;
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
  String _selectedAvatar = 'human';
  bool _showAvatarSelector = false;
  bool _use3DModels = false; // Will be set to true when 3D models are available
  
  // Available 3D avatars
  final List<AvatarOption> _avatarOptions = [
    AvatarOption(
      id: 'human',
      name: 'Human',
      modelPath: 'assets/3d_models/human_avatar.glb',
      icon: Icons.person,
      description: 'Realistic human avatar',
    ),
    AvatarOption(
      id: 'bird',
      name: 'Bird',
      modelPath: 'assets/3d_models/bird_avatar.glb',
      icon: Icons.flutter_dash,
      description: 'Flying bird avatar',
    ),
    AvatarOption(
      id: 'robot',
      name: 'Robot',
      modelPath: 'assets/3d_models/robot_avatar.glb',
      icon: Icons.smart_toy,
      description: 'Futuristic robot avatar',
    ),
    AvatarOption(
      id: 'animal',
      name: 'Animal',
      modelPath: 'assets/3d_models/animal_avatar.glb',
      icon: Icons.pets,
      description: 'Cute animal avatar',
    ),
    AvatarOption(
      id: 'fantasy',
      name: 'Fantasy',
      modelPath: 'assets/3d_models/fantasy_avatar.glb',
      icon: Icons.auto_awesome,
      description: 'Magical fantasy character',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _check3DModelsAvailability();
  }

  void _check3DModelsAvailability() {
    // For now, we'll use 2D avatars until 3D models are added
    // In the future, this could check if the GLB files exist
    setState(() {
      _use3DModels = false;
    });
  }

  void _changeAvatar(String avatarId) {
    setState(() {
      _selectedAvatar = avatarId;
      _showAvatarSelector = false;
    });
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
                  'Select Avatar:',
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
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        
        // 3D Model Status
        if (!_use3DModels)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.info, color: Colors.orange.shade600, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Using 2D Avatar System - Add 3D models to assets/3d_models/ for 3D experience',
                    style: TextStyle(
                      color: Colors.orange.shade700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        
        // Avatar Display
        if (_use3DModels)
          _build3DAvatar()
        else
          _build2DAvatar(),
        
        // Avatar Controls (only for 3D)
        if (_use3DModels)
          Container(
            margin: const EdgeInsets.only(top: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.rotate_left),
                  tooltip: 'Rotate Left',
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.center_focus_strong),
                  tooltip: 'Reset View',
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.rotate_right),
                  tooltip: 'Rotate Right',
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.zoom_in),
                  tooltip: 'Zoom In',
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.zoom_out),
                  tooltip: 'Zoom Out',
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
              if (!_use3DModels) ...[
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
            ],
          ),
        ),
      ],
    );
  }

  Widget _build3DAvatar() {
    // Placeholder for 3D avatar - will be implemented when 3D models are available
    return Container(
      width: 300,
      height: 400,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.view_in_ar, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              '3D Avatar Placeholder',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Add 3D models to enable\nfull 3D experience',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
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
}

class AvatarOption {
  final String id;
  final String name;
  final String modelPath;
  final IconData icon;
  final String description;

  AvatarOption({
    required this.id,
    required this.name,
    required this.modelPath,
    required this.icon,
    required this.description,
  });
} 