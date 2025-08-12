import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../services/sign_mapping.dart';

class AvatarWidget extends StatefulWidget {
  final String? initialUrl;
  final String? fallbackGifPath;
  final double width;
  final double height;
  final bool showControls;
  final VoidCallback? onWebViewError;
  final VoidCallback? onWebViewLoaded;

  const AvatarWidget({
    super.key,
    this.initialUrl,
    this.fallbackGifPath,
    this.width = 300,
    this.height = 400,
    this.showControls = true,
    this.onWebViewError,
    this.onWebViewLoaded,
  });

  @override
  State<AvatarWidget> createState() => _AvatarWidgetState();
}

class _AvatarWidgetState extends State<AvatarWidget> {
  late WebViewController _webViewController;
  bool _isWebViewLoading = true;
  bool _hasWebViewError = false;
  String? _currentUrl;
  String? _currentSignKey;

  @override
  void initState() {
    super.initState();
    _currentUrl = widget.initialUrl ?? _getDefaultAvatarUrl();
    _initializeWebView();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: _hasWebViewError || _currentUrl == null
            ? _buildFallbackWidget()
            : _buildWebViewWidget(),
      ),
    );
  }

  Widget _buildWebViewWidget() {
    return Stack(
      children: [
        WebViewWidget(
          controller: _webViewController,
        ),
        if (_isWebViewLoading)
          const Center(
            child: CircularProgressIndicator(),
          ),
        if (widget.showControls)
          Positioned(
            top: 8,
            right: 8,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildControlButton(
                  icon: Icons.refresh,
                  onPressed: _reloadWebView,
                  tooltip: 'Reload',
                ),
                const SizedBox(width: 8),
                _buildControlButton(
                  icon: Icons.bug_report,
                  onPressed: _showDebugInfo,
                  tooltip: 'Debug Info',
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildFallbackWidget() {
    return Container(
      color: Colors.grey[200],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person,
            size: 64,
            color: Colors.grey[600],
          ),
          const SizedBox(height: 16),
          Text(
            'Avatar Display',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          if (_currentSignKey != null)
            Text(
              'Sign: $_currentSignKey',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _retryWebView,
            child: const Text('Retry WebView'),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 20),
        onPressed: onPressed,
        tooltip: tooltip,
        constraints: const BoxConstraints(
          minWidth: 36,
          minHeight: 36,
        ),
      ),
    );
  }

  void _initializeWebView() {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isWebViewLoading = true;
              _hasWebViewError = false;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isWebViewLoading = false;
            });
            widget.onWebViewLoaded?.call();
          },
          onWebResourceError: (WebResourceError error) {
            setState(() {
              _isWebViewLoading = false;
              _hasWebViewError = true;
            });
            print('WebView error: ${error.description}');
            widget.onWebViewError?.call();
          },
        ),
      );

    if (_currentUrl != null) {
      _webViewController.loadRequest(Uri.parse(_currentUrl!));
    }
  }

  /// Play a specific sign animation by updating the WebView URL
  void playSign(String signKey) {
    _currentSignKey = signKey;
    
    // Get the mapped asset path
    final assetPath = SignMappingService.mapTextToSignAsset(signKey);
    
    if (assetPath == SignMappingService.fallbackAsset) {
      // Use fallback or default avatar
      _updateWebViewUrl(_getDefaultAvatarUrl());
    } else {
      // Try to load the sign animation URL
      final signUrl = _buildSignAnimationUrl(assetPath);
      _updateWebViewUrl(signUrl);
    }
    
    // Try to communicate with HTML file via JavaScript
    _tryJavaScriptCommunication(signKey);
  }
  
  /// Try to communicate with HTML file via JavaScript
  void _tryJavaScriptCommunication(String signKey) {
    try {
      final script = 'playSign("$signKey");';
      _webViewController.runJavaScript(script);
    } catch (e) {
      print('JavaScript communication failed: $e');
    }
  }

  /// Update the WebView with a new URL
  void _updateWebViewUrl(String url) {
    setState(() {
      _currentUrl = url;
      _hasWebViewError = false;
      _isWebViewLoading = true;
    });
    
    try {
      _webViewController.loadRequest(Uri.parse(url));
    } catch (e) {
      print('Failed to load URL: $url, error: $e');
      setState(() {
        _hasWebViewError = true;
        _isWebViewLoading = false;
      });
    }
  }

  /// Build URL for sign animation (Ready Player Me or custom WebGL)
  String _buildSignAnimationUrl(String assetPath) {
    // Example: Ready Player Me avatar with animation
    // You can customize this based on your avatar service
    if (assetPath.contains('FALLBACK_FINGERSPELL')) {
      return _getDefaultAvatarUrl();
    }
    
    // For custom WebGL animations, you might have a hosted service
    // Example: return 'https://your-domain.com/signs/$assetPath';
    
    // For now, return the default avatar
    return _getDefaultAvatarUrl();
  }

  /// Get default avatar URL (Ready Player Me example)
  String _getDefaultAvatarUrl() {
    // Use local HTML file as default (more reliable)
    return 'file:///assets/avatar_viewer.html';
    
    // Alternative: Ready Player Me avatar URL
    // return 'https://models.readyplayer.me/64f7b8b8b8b8b8b8b8b8b8b.glb';
  }

  /// Reload the current WebView
  void _reloadWebView() {
    if (_currentUrl != null) {
      _webViewController.reload();
    }
  }

  /// Retry loading WebView after error
  void _retryWebView() {
    _initializeWebView();
  }

  /// Show debug information
  void _showDebugInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Avatar Widget Debug Info'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Current URL: ${_currentUrl ?? "None"}'),
            Text('Current Sign: ${_currentSignKey ?? "None"}'),
            Text('WebView Loading: $_isWebViewLoading'),
            Text('WebView Error: $_hasWebViewError'),
            Text('Sign Mapping Initialized: ${SignMappingService.isInitialized}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  /// Get current sign key
  String? get currentSignKey => _currentSignKey;

  /// Get current URL
  String? get currentUrl => _currentUrl;

  /// Check if WebView is loading
  bool get isWebViewLoading => _isWebViewLoading;

  /// Check if WebView has error
  bool get hasWebViewError => _hasWebViewError;
} 