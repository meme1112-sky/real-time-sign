import 'package:flutter/material.dart';
import 'package:vector_math/vector_math.dart' as vector;
import 'dart:math' as math;

class Real3DAvatar extends StatefulWidget {
  final String? signText;
  final String language;
  final bool isAnimating;
  final bool isListening;

  const Real3DAvatar({
    super.key,
    this.signText,
    required this.language,
    this.isAnimating = false,
    this.isListening = false,
  });

  @override
  State<Real3DAvatar> createState() => _Real3DAvatarState();
}

class _Real3DAvatarState extends State<Real3DAvatar>
    with TickerProviderStateMixin {
  late AnimationController _breathingController;
  late AnimationController _gestureController;
  late AnimationController _headController;
  late AnimationController _eyeController;
  late AnimationController _mouthController;
  
  late Animation<double> _breathingAnimation;
  late Animation<double> _gestureAnimation;
  late Animation<double> _headAnimation;
  late Animation<double> _eyeAnimation;
  late Animation<double> _mouthAnimation;

  // 3D model data for realistic rendering
  List<double> _vertices = [];
  List<int> _indices = [];
  List<double> _normals = [];
  List<double> _texCoords = [];

  @override
  void initState() {
    super.initState();
    
    // Initialize all animation controllers
    _breathingController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    
    _gestureController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _headController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    
    _eyeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _mouthController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    // Create animations
    _breathingAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _breathingController,
      curve: Curves.easeInOut,
    ));

    _gestureAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _gestureController,
      curve: Curves.elasticOut,
    ));

    _headAnimation = Tween<double>(
      begin: 0.0,
      end: 2 * math.pi,
    ).animate(CurvedAnimation(
      parent: _headController,
      curve: Curves.easeInOut,
    ));

    _eyeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _eyeController,
      curve: Curves.easeInOut,
    ));

    _mouthAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _mouthController,
      curve: Curves.easeInOut,
    ));

    // Start breathing animation (always on)
    _breathingController.repeat(reverse: true);
    
    // Start other animations if needed
    if (widget.isAnimating) {
      _startAnimations();
    }
    
    // Initialize 3D model data
    _initialize3DModel();
  }

  void _initialize3DModel() {
    // Create realistic human head vertices (simplified but realistic)
    _createHumanHead();
  }

  void _createHumanHead() {
    // Create a realistic human head using spherical coordinates
    const int segments = 32;
    const int rings = 16;
    const double radius = 1.0;
    
    for (int ring = 0; ring <= rings; ring++) {
      final double phi = (ring * math.pi) / rings;
      final double y = radius * math.cos(phi);
      final double ringRadius = radius * math.sin(phi);
      
      for (int segment = 0; segment <= segments; segment++) {
        final double theta = (segment * 2 * math.pi) / segments;
        final double x = ringRadius * math.cos(theta);
        final double z = ringRadius * math.sin(theta);
        
        // Add vertex position
        _vertices.addAll([x, y, z]);
        
        // Add normal
        final vector.Vector3 normal = vector.Vector3(x, y, z).normalized();
        _normals.addAll([normal.x, normal.y, normal.z]);
        
        // Add texture coordinates
        _texCoords.addAll([segment / segments, ring / rings]);
      }
    }
    
    // Create indices for triangles
    for (int ring = 0; ring < rings; ring++) {
      for (int segment = 0; segment < segments; segment++) {
        final int current = ring * (segments + 1) + segment;
        final int next = current + segments + 1;
        
        // First triangle
        _indices.addAll([current, next, current + 1]);
        
        // Second triangle
        _indices.addAll([next, next + 1, current + 1]);
      }
    }
  }

  @override
  void didUpdateWidget(Real3DAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isAnimating != oldWidget.isAnimating) {
      if (widget.isAnimating) {
        _startAnimations();
      } else {
        _stopAnimations();
      }
    }
    
    if (widget.isListening != oldWidget.isListening) {
      if (widget.isListening) {
        _startListeningAnimations();
      } else {
        _stopListeningAnimations();
      }
    }
  }

  void _startAnimations() {
    _gestureController.repeat(reverse: true);
    _headController.repeat();
    _eyeController.repeat(reverse: true);
    _mouthController.repeat(reverse: true);
  }

  void _stopAnimations() {
    _gestureController.stop();
    _headController.stop();
    _eyeController.stop();
    _mouthController.stop();
  }

  void _startListeningAnimations() {
    _gestureController.repeat(reverse: true);
    _eyeController.repeat(reverse: true);
  }

  void _stopListeningAnimations() {
    _gestureController.stop();
    _eyeController.stop();
  }

  @override
  void dispose() {
    _breathingController.dispose();
    _gestureController.dispose();
    _headController.dispose();
    _eyeController.dispose();
    _mouthController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      height: 450,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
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
        borderRadius: BorderRadius.circular(25),
        child: Stack(
          children: [
            // 3D WebGL Canvas
            _build3DCanvas(),
            
            // Floating sign language symbols
            if (widget.isAnimating) _buildFloatingSymbols(),
            
            // Sign text overlay
            if (widget.signText != null) _buildSignTextOverlay(),
            
            // Language indicator (simple text, no flags)
            _buildLanguageIndicator(),
          ],
        ),
      ),
    );
  }

  Widget _build3DCanvas() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade100,
            Colors.purple.shade100,
            Colors.blue.shade200,
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
      child: Center(
        child: AnimatedBuilder(
          animation: Listenable.merge([
            _breathingAnimation,
            _gestureAnimation,
            _headAnimation,
            _eyeAnimation,
            _mouthAnimation,
          ]),
          builder: (context, child) {
            return Transform(
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001) // Perspective
                ..rotateY(_headAnimation.value * 0.1)
                ..rotateX(_breathingAnimation.value * 0.05),
              alignment: Alignment.center,
              child: _build3DModel(),
            );
          },
        ),
      ),
    );
  }

  Widget _build3DModel() {
    return Container(
      width: 250,
      height: 350,
      child: CustomPaint(
        painter: Realistic3DAvatarPainter(
          breathingAnimation: _breathingAnimation,
          gestureAnimation: _gestureAnimation,
          headAnimation: _headAnimation,
          eyeAnimation: _eyeAnimation,
          mouthAnimation: _mouthAnimation,
          language: widget.language,
          isListening: widget.isListening,
          vertices: _vertices,
          indices: _indices,
          normals: _normals,
          texCoords: _texCoords,
        ),
      ),
    );
  }

  Widget _buildFloatingSymbols() {
    return Positioned.fill(
      child: CustomPaint(
        painter: FloatingSymbolsPainter(
          animation: _gestureAnimation,
          language: widget.language,
        ),
      ),
    );
  }

  Widget _buildSignTextOverlay() {
    return Positioned(
      bottom: 30,
      left: 20,
      right: 20,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 5),
              spreadRadius: 2,
            ),
          ],
        ),
        child: Text(
          widget.signText!,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.blue.shade800,
            height: 1.3,
            shadows: [
              Shadow(
                color: Colors.black.withOpacity(0.1),
                offset: const Offset(0, 1),
                blurRadius: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageIndicator() {
    return Positioned(
      top: 20,
      right: 20,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.language,
              size: 16,
              color: widget.language == 'en' ? Colors.blue.shade800 : Colors.green.shade800,
            ),
            const SizedBox(width: 8),
            Text(
              widget.language == 'en' ? 'EN' : 'عربي',
              style: TextStyle(
                color: widget.language == 'en' ? Colors.blue.shade800 : Colors.green.shade800,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Realistic3DAvatarPainter extends CustomPainter {
  final Animation<double> breathingAnimation;
  final Animation<double> gestureAnimation;
  final Animation<double> headAnimation;
  final Animation<double> eyeAnimation;
  final Animation<double> mouthAnimation;
  final String language;
  final bool isListening;
  final List<double> vertices;
  final List<int> indices;
  final List<double> normals;
  final List<double> texCoords;

  Realistic3DAvatarPainter({
    required this.breathingAnimation,
    required this.gestureAnimation,
    required this.headAnimation,
    required this.eyeAnimation,
    required this.mouthAnimation,
    required this.language,
    required this.isListening,
    required this.vertices,
    required this.indices,
    required this.normals,
    required this.texCoords,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    
    // Enable anti-aliasing
    canvas.save();
    
    // Draw realistic 3D head with depth
    _drawRealisticHead(canvas, size, center);
    
    // Draw realistic eyes with proper anatomy
    _drawRealisticEyes(canvas, size, center);
    
    // Draw realistic mouth with lips
    _drawRealisticMouth(canvas, size, center);
    
    // Draw realistic neck and shoulders
    _drawRealisticNeck(canvas, size, center);
    
    // Draw realistic arms with proper joints
    _drawRealisticArms(canvas, size, center);
    
    // Draw realistic hands with fingers
    _drawRealisticHands(canvas, size, center);
    
    // Draw clothing with realistic folds
    _drawRealisticClothing(canvas, size, center);
    
    canvas.restore();
  }

  void _drawRealisticHead(Canvas canvas, Size size, Offset center) {
    final headRadius = size.width * 0.15;
    final headY = center.dy - size.height * 0.25;
    
    // Create realistic head shape with multiple layers for depth
    for (int i = 0; i < 5; i++) {
      final depth = i * 1.5;
      final scale = 1.0 - (i * 0.08);
      
      final paint = Paint()
        ..style = PaintingStyle.fill
        ..color = _getSkinTone().withOpacity(1.0 - (i * 0.15))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1);
      
      // Add subtle head movement
      final headOffset = math.sin(headAnimation.value * math.pi) * 2;
      
      final headCenter = Offset(
        center.dx + headOffset,
        headY + depth,
      );
      
      // Draw realistic head shape (more oval than perfect circle)
      final headRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: headCenter,
          width: headRadius * scale * 1.1, // Slightly wider
          height: headRadius * scale * 1.3, // Slightly taller
        ),
        Radius.circular(headRadius * scale * 0.8),
      );
      
      canvas.drawRRect(headRect, paint);
    }
    
    // Add hair
    _drawRealisticHair(canvas, size, center, headY, headRadius);
  }

  void _drawRealisticHair(Canvas canvas, Size size, Offset center, double headY, double headRadius) {
    final hairPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.brown.shade700;
    
    // Draw hair as multiple curved shapes
    final hairPath = Path();
    final hairTop = headY - headRadius * 0.8;
    final hairBottom = headY + headRadius * 0.3;
    
    hairPath.moveTo(center.dx - headRadius * 0.9, hairTop);
    hairPath.quadraticBezierTo(
      center.dx - headRadius * 0.7, hairTop - headRadius * 0.2,
      center.dx, hairTop - headRadius * 0.3,
    );
    hairPath.quadraticBezierTo(
      center.dx + headRadius * 0.7, hairTop - headRadius * 0.2,
      center.dx + headRadius * 0.9, hairTop,
    );
    hairPath.lineTo(center.dx + headRadius * 0.8, hairBottom);
    hairPath.quadraticBezierTo(
      center.dx + headRadius * 0.4, hairBottom + headRadius * 0.1,
      center.dx, hairBottom + headRadius * 0.15,
    );
    hairPath.quadraticBezierTo(
      center.dx - headRadius * 0.4, hairBottom + headRadius * 0.1,
      center.dx - headRadius * 0.8, hairBottom,
    );
    hairPath.close();
    
    canvas.drawPath(hairPath, hairPaint);
  }

  void _drawRealisticEyes(Canvas canvas, Size size, Offset center) {
    final headY = center.dy - size.height * 0.25;
    final eyeRadius = size.width * 0.035;
    
    // Eye sockets (deeper, more realistic)
    final socketPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = _getSkinTone().withOpacity(0.7);
    
    // Left eye socket
    final leftEyeCenter = Offset(
      center.dx - size.width * 0.08,
      headY - size.height * 0.02,
    );
    
    // Draw eye socket with depth
    for (int i = 0; i < 3; i++) {
      final depth = i * 1.0;
      final scale = 1.0 - (i * 0.15);
      
      final socketPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = _getSkinTone().withOpacity(0.8 - (i * 0.2));
      
      canvas.drawCircle(
        Offset(leftEyeCenter.dx, leftEyeCenter.dy + depth),
        eyeRadius * 1.3 * scale,
        socketPaint,
      );
    }
    
    // Right eye socket
    final rightEyeCenter = Offset(
      center.dx + size.width * 0.08,
      headY - size.height * 0.02,
    );
    
    for (int i = 0; i < 3; i++) {
      final depth = i * 1.0;
      final scale = 1.0 - (i * 0.15);
      
      final socketPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = _getSkinTone().withOpacity(0.8 - (i * 0.2));
      
      canvas.drawCircle(
        Offset(rightEyeCenter.dx, rightEyeCenter.dy + depth),
        eyeRadius * 1.3 * scale,
        socketPaint,
      );
    }
    
    // Eye whites
    final whitePaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white;
    
    canvas.drawCircle(leftEyeCenter, eyeRadius, whitePaint);
    canvas.drawCircle(rightEyeCenter, eyeRadius, whitePaint);
    
    // Iris (colored part)
    final irisPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.brown.shade600;
    
    final irisRadius = eyeRadius * 0.6;
    canvas.drawCircle(leftEyeCenter, irisRadius, irisPaint);
    canvas.drawCircle(rightEyeCenter, irisRadius, irisPaint);
    
    // Pupils with animation
    final pupilPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.black;
    
    final pupilRadius = irisRadius * 0.5;
    final pupilOffset = math.sin(eyeAnimation.value * math.pi) * 1.5;
    
    canvas.drawCircle(
      Offset(leftEyeCenter.dx + pupilOffset, leftEyeCenter.dy),
      pupilRadius,
      pupilPaint,
    );
    
    canvas.drawCircle(
      Offset(rightEyeCenter.dx + pupilOffset, rightEyeCenter.dy),
      pupilRadius,
      pupilPaint,
    );
    
    // Eye highlights
    final highlightPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white;
    
    canvas.drawCircle(
      Offset(leftEyeCenter.dx - 2, leftEyeCenter.dy - 2),
      eyeRadius * 0.3,
      highlightPaint,
    );
    
    canvas.drawCircle(
      Offset(rightEyeCenter.dx - 2, rightEyeCenter.dy - 2),
      eyeRadius * 0.3,
      highlightPaint,
    );
  }

  void _drawRealisticMouth(Canvas canvas, Size size, Offset center) {
    final headY = center.dy - size.height * 0.25;
    final mouthWidth = size.width * 0.12;
    final mouthHeight = size.height * 0.04;
    
    final mouthCenter = Offset(center.dx, headY + size.height * 0.08);
    
    // Draw lips with realistic shape
    final lipsPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.pink.shade300;
    
    // Upper lip
    final upperLipPath = Path();
    upperLipPath.moveTo(mouthCenter.dx - mouthWidth / 2, mouthCenter.dy);
    upperLipPath.quadraticBezierTo(
      mouthCenter.dx, mouthCenter.dy - mouthHeight * 0.8,
      mouthCenter.dx + mouthWidth / 2, mouthCenter.dy,
    );
    upperLipPath.quadraticBezierTo(
      mouthCenter.dx, mouthCenter.dy + mouthHeight * 0.3,
      mouthCenter.dx - mouthWidth / 2, mouthCenter.dy,
    );
    
    canvas.drawPath(upperLipPath, lipsPaint);
    
    // Lower lip
    final lowerLipPath = Path();
    lowerLipPath.moveTo(mouthCenter.dx - mouthWidth / 2, mouthCenter.dy);
    lowerLipPath.quadraticBezierTo(
      mouthCenter.dx, mouthCenter.dy + mouthHeight * 0.8,
      mouthCenter.dx + mouthWidth / 2, mouthCenter.dy,
    );
    lowerLipPath.quadraticBezierTo(
      mouthCenter.dx, mouthCenter.dy - mouthHeight * 0.3,
      mouthCenter.dx - mouthWidth / 2, mouthCenter.dy,
    );
    
    canvas.drawPath(lowerLipPath, lipsPaint);
    
    // Mouth opening animation
    if (mouthAnimation.value > 0.5) {
      final openingPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = Colors.black.withOpacity(0.3);
      
      final openingHeight = mouthHeight * (mouthAnimation.value - 0.5) * 2;
      canvas.drawRect(
        Rect.fromCenter(
          center: mouthCenter,
          width: mouthWidth * 0.6,
          height: openingHeight,
        ),
        openingPaint,
      );
    }
  }

  void _drawRealisticNeck(Canvas canvas, Size size, Offset center) {
    final neckWidth = size.width * 0.12;
    final neckHeight = size.height * 0.15;
    final neckY = center.dy - size.height * 0.05;
    
    // Draw neck with depth
    for (int i = 0; i < 3; i++) {
      final depth = i * 1.0;
      final scale = 1.0 - (i * 0.1);
      
      final neckPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = _getSkinTone().withOpacity(1.0 - (i * 0.2));
      
      final neckRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx, neckY + depth),
          width: neckWidth * scale,
          height: neckHeight * scale,
        ),
        Radius.circular(neckWidth * 0.3 * scale),
      );
      
      canvas.drawRRect(neckRect, neckPaint);
    }
  }

  void _drawRealisticArms(Canvas canvas, Size size, Offset center) {
    final armWidth = size.width * 0.08;
    final armLength = size.height * 0.25;
    
    // Left arm (signing arm) with realistic joints
    final leftShoulder = Offset(
      center.dx - size.width * 0.25,
      center.dy - size.height * 0.1,
    );
    
    final leftElbow = Offset(
      center.dx - size.width * 0.35 + (math.sin(gestureAnimation.value * math.pi) * 10),
      center.dy - size.height * 0.15 + (math.cos(gestureAnimation.value * math.pi) * 8),
    );
    
    final leftWrist = Offset(
      center.dx - size.width * 0.4 + (math.sin(gestureAnimation.value * math.pi) * 15),
      center.dy - size.height * 0.2 + (math.cos(gestureAnimation.value * math.pi) * 10),
    );
    
    // Right arm
    final rightShoulder = Offset(
      center.dx + size.width * 0.25,
      center.dy - size.height * 0.1,
    );
    
    final rightElbow = Offset(
      center.dx + size.width * 0.35,
      center.dy - size.height * 0.15,
    );
    
    final rightWrist = Offset(
      center.dx + size.width * 0.4,
      center.dy - size.height * 0.15,
    );
    
    // Draw arms with realistic depth and joints
    _drawRealisticArmSegment(canvas, leftShoulder, leftElbow, armWidth, 'left');
    _drawRealisticArmSegment(canvas, leftElbow, leftWrist, armWidth * 0.8, 'left');
    _drawRealisticArmSegment(canvas, rightShoulder, rightElbow, armWidth, 'right');
    _drawRealisticArmSegment(canvas, rightElbow, rightWrist, armWidth * 0.8, 'right');
  }

  void _drawRealisticArmSegment(Canvas canvas, Offset start, Offset end, double width, String side) {
    // Draw arm segment with depth
    for (int i = 0; i < 3; i++) {
      final depth = i * 1.0;
      final scale = 1.0 - (i * 0.1);
      
      final armPaint = Paint()
        ..style = PaintingStyle.stroke
        ..color = _getSkinTone().withOpacity(1.0 - (i * 0.2))
        ..strokeWidth = width * scale
        ..strokeCap = StrokeCap.round;
      
      canvas.drawLine(
        Offset(start.dx, start.dy + depth),
        Offset(end.dx, end.dy + depth),
        armPaint,
      );
    }
    
    // Draw joint (elbow/shoulder)
    final jointPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = _getSkinTone();
    
    final jointRadius = width * 0.6;
    canvas.drawCircle(start, jointRadius, jointPaint);
    canvas.drawCircle(end, jointRadius, jointPaint);
  }

  void _drawRealisticHands(Canvas canvas, Size size, Offset center) {
    final handRadius = size.width * 0.05;
    
    // Left hand (signing hand)
    final leftHandCenter = Offset(
      center.dx - size.width * 0.4 + (math.sin(gestureAnimation.value * math.pi) * 15),
      center.dy - size.height * 0.2 + (math.cos(gestureAnimation.value * math.pi) * 10),
    );
    
    // Right hand
    final rightHandCenter = Offset(
      center.dx + size.width * 0.4,
      center.dy - size.height * 0.15,
    );
    
    // Draw hands with realistic depth
    for (int i = 0; i < 3; i++) {
      final depth = i * 1.0;
      final scale = 1.0 - (i * 0.1);
      
      final handPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = _getSkinTone().withOpacity(1.0 - (i * 0.2));
      
      final handStrokePaint = Paint()
        ..style = PaintingStyle.stroke
        ..color = _getSkinTone().withOpacity(0.8 - (i * 0.2))
        ..strokeWidth = 2;
      
      // Left hand
      canvas.drawCircle(
        Offset(leftHandCenter.dx, leftHandCenter.dy + depth),
        handRadius * scale,
        handPaint,
      );
      canvas.drawCircle(
        Offset(leftHandCenter.dx, leftHandCenter.dy + depth),
        handRadius * scale,
        handStrokePaint,
      );
      
      // Right hand
      canvas.drawCircle(
        Offset(rightHandCenter.dx, rightHandCenter.dy + depth),
        handRadius * scale,
        handPaint,
      );
      canvas.drawCircle(
        Offset(rightHandCenter.dx, rightHandCenter.dy + depth),
        handRadius * scale,
        handStrokePaint,
      );
    }
    
    // Add sign language symbols around the signing hand
    _drawSignSymbols(canvas, leftHandCenter);
  }

  void _drawSignSymbols(Canvas canvas, Offset handPosition) {
    final symbolPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.orange.shade600
      ..strokeWidth = 3;
    
    final symbolFillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.orange.shade200.withOpacity(0.3);
    
    if (language == 'en') {
      // English sign symbols
      _drawEnglishSignSymbols(canvas, handPosition, symbolPaint, symbolFillPaint);
    } else {
      // Arabic sign symbols
      _drawArabicSignSymbols(canvas, handPosition, symbolPaint, symbolFillPaint);
    }
  }

  void _drawEnglishSignSymbols(Canvas canvas, Offset position, Paint paint, Paint fillPaint) {
    final symbols = ['A', 'B', 'C', 'D'];
    
    for (int i = 0; i < symbols.length; i++) {
      final angle = (i * math.pi * 2) / symbols.length;
      final radius = 30.0;
      final offset = Offset(
        position.dx + math.cos(angle) * radius,
        position.dy + math.sin(angle) * radius,
      );
      
      // Draw symbol background
      canvas.drawCircle(offset, 12, fillPaint);
      canvas.drawCircle(offset, 12, paint);
      
      // Draw letter
      final textPainter = TextPainter(
        text: TextSpan(
          text: symbols[i],
          style: const TextStyle(
            color: Colors.orange,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        offset - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }
  }

  void _drawArabicSignSymbols(Canvas canvas, Offset position, Paint paint, Paint fillPaint) {
    final symbols = ['أ', 'ب', 'ت', 'ث'];
    
    for (int i = 0; i < symbols.length; i++) {
      final angle = (i * math.pi * 2) / symbols.length;
      final radius = 30.0;
      final offset = Offset(
        position.dx + math.cos(angle) * radius,
        position.dy + math.sin(angle) * radius,
      );
      
      // Draw symbol background
      canvas.drawCircle(offset, 12, fillPaint);
      canvas.drawCircle(offset, 12, paint);
      
      // Draw Arabic letter
      final textPainter = TextPainter(
        text: TextSpan(
          text: symbols[i],
          style: const TextStyle(
            color: Colors.orange,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.rtl,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        offset - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }
  }

  void _drawRealisticClothing(Canvas canvas, Size size, Offset center) {
    // Draw shirt collar
    final collarPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white.withOpacity(0.9);
    
    final collarRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy - size.height * 0.15),
        width: size.width * 0.3,
        height: size.height * 0.08,
      ),
      const Radius.circular(15),
    );
    
    canvas.drawRRect(collarRect, collarPaint);
    
    // Draw shirt with realistic folds
    final shirtPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.blue.shade600;
    
    final shirtRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + size.height * 0.1),
        width: size.width * 0.4,
        height: size.height * 0.3,
      ),
      const Radius.circular(20),
    );
    
    canvas.drawRRect(shirtRect, shirtPaint);
    
    // Draw shirt buttons
    final buttonPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white;
    
    for (int i = 0; i < 3; i++) {
      final buttonY = center.dy - size.height * 0.05 + (i * size.height * 0.08);
      canvas.drawCircle(
        Offset(center.dx, buttonY),
        3,
        buttonPaint,
      );
    }
  }

  Color _getSkinTone() {
    // Return a realistic skin tone
    return Colors.orange.shade200;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class FloatingSymbolsPainter extends CustomPainter {
  final Animation<double> animation;
  final String language;

  FloatingSymbolsPainter({
    required this.animation,
    required this.language,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.orange.shade400.withOpacity(0.6)
      ..strokeWidth = 2;
    
    final symbols = language == 'en' 
        ? ['A', 'B', 'C', 'D', 'E']
        : ['أ', 'ب', 'ت', 'ث', 'ج'];
    
    for (int i = 0; i < symbols.length; i++) {
      final angle = animation.value * math.pi * 2 + (i * math.pi * 2) / symbols.length;
      final radius = 80.0 + (i * 10.0);
      final offset = Offset(
        size.width / 2 + math.cos(angle) * radius,
        size.height / 2 + math.sin(angle) * radius,
      );
      
      // Draw floating symbol
      canvas.drawCircle(offset, 8, paint);
      
      // Draw symbol text
      final textPainter = TextPainter(
        text: TextSpan(
          text: symbols[i],
          style: TextStyle(
            color: Colors.orange.shade600,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: language == 'en' ? TextDirection.ltr : TextDirection.rtl,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        offset - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
} 