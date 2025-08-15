import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// Google Meet-style permission dialog
class PermissionDialog extends StatelessWidget {
  final String title;
  final String message;
  final String permissionType;
  final VoidCallback? onGranted;
  final VoidCallback? onDenied;

  const PermissionDialog({
    super.key,
    required this.title,
    required this.message,
    required this.permissionType,
    this.onGranted,
    this.onDenied,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Row(
        children: [
          Icon(
            _getPermissionIcon(),
            color: Colors.blue.shade600,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: Colors.blue.shade600,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'This permission is required for the app to work properly.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.blue.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onDenied?.call();
          },
          child: Text(
            'Not Now',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 16,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: () async {
            Navigator.of(context).pop();
            final granted = await _requestPermission();
            if (granted) {
              onGranted?.call();
            } else {
              onDenied?.call();
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue.shade600,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Allow',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  /// Get appropriate icon for permission type
  IconData _getPermissionIcon() {
    switch (permissionType.toLowerCase()) {
      case 'microphone':
      case 'mic':
        return Icons.mic;
      case 'camera':
        return Icons.camera_alt;
      case 'storage':
        return Icons.folder;
      default:
        return Icons.security;
    }
  }

  /// Request the specific permission
  Future<bool> _requestPermission() async {
    try {
      Permission permission;
      
      switch (permissionType.toLowerCase()) {
        case 'microphone':
        case 'mic':
          permission = Permission.microphone;
          break;
        case 'camera':
          permission = Permission.camera;
          break;
        case 'storage':
          permission = Permission.storage;
          break;
        default:
          return false;
      }
      
      final status = await permission.request();
      return status.isGranted;
    } catch (e) {
      print('❌ Permission request failed: $e');
      return false;
    }
  }
}

/// Show permission dialog
Future<bool> showPermissionDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String permissionType,
  VoidCallback? onGranted,
  VoidCallback? onDenied,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => PermissionDialog(
      title: title,
      message: message,
      permissionType: permissionType,
      onGranted: onGranted,
      onDenied: onDenied,
    ),
  );
  
  return result ?? false;
}

/// Show microphone permission dialog specifically
Future<bool> showMicrophonePermissionDialog({
  required BuildContext context,
  VoidCallback? onGranted,
  VoidCallback? onDenied,
}) async {
  return showPermissionDialog(
    context: context,
    title: 'Microphone Access',
    message: 'This app needs access to your microphone to convert speech to sign language. Please allow microphone access to continue.',
    permissionType: 'microphone',
    onGranted: onGranted,
    onDenied: onDenied,
  );
}

/// Show camera permission dialog specifically
Future<bool> showCameraPermissionDialog({
  required BuildContext context,
  VoidCallback? onGranted,
  VoidCallback? onDenied,
}) async {
  return showPermissionDialog(
    context: context,
    title: 'Camera Access',
    message: 'This app needs access to your camera for video features. Please allow camera access to continue.',
    permissionType: 'camera',
    onGranted: onGranted,
    onDenied: onDenied,
  );
} 