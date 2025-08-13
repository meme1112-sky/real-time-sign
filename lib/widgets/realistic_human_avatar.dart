import 'package:flutter/material.dart';
import 'package:vector_math/vector_math.dart' as vector;
import 'dart:math' as math;

class RealisticHumanAvatar extends StatefulWidget {
  final String? signText;
  final String language;
  final bool isAnimating;
  final bool isListening;

  const RealisticHumanAvatar({
    super.key,
    this.signText,
    required this.language,
    this.isAnimating = false,
    this.isListening = false,
  });

  @override
  State<RealisticHumanAvatar> createState() => _RealisticHumanAvatarState();
}

class _RealisticHumanAvatarState extends State<RealisticHumanAvatar>
    with TickerProviderStateMixin {
  late AnimationController _breathingController;
  late AnimationController _gestureController;
  late AnimationController _headController;
  late AnimationController _eyeController;
  late AnimationController _mouthController;
  late AnimationController _blinkController;
  
  late Animation<double> _breathingAnimation;
  late Animation<double> _gestureAnimation;
  late Animation<double> _headAnimation;
  late Animation<double> _eyeAnimation;
  late Animation<double> _mouthAnimation;
  late Animation<double> _blinkAnimation;

  @override
  void initState() {
    super.initState();
    
    // Initialize all animation controllers
    _breathingController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    
    _gestureController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _headController = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    );
    
    _eyeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _mouthController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _blinkController = AnimationController(
      duration: const Duration(milliseconds: 300),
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

    _blinkAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _blinkController,
      curve: Curves.easeInOut,
    ));

    // Start breathing animation (always on)
    _breathingController.repeat(reverse: true);
    
    // Start blinking randomly
    _startBlinking();
    
    // Start other animations if needed
    if (widget.isAnimating) {
      _startAnimations();
    }
  }

  void _startBlinking() {
    Future.delayed(Duration(milliseconds: 2000 + math.Random().nextInt(3000)), () {
      if (mounted) {
        _blinkController.forward().then((_) {
          _blinkController.reverse().then((_) {
            _startBlinking();
          });
        });
      }
    });
  }

  @override
  void didUpdateWidget(RealisticHumanAvatar oldWidget) {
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
    _blinkController.dispose();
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
            // Background
            _buildBackground(),
            
            // Main Human Avatar
            _buildHumanAvatar(),
            
            // Floating sign language symbols
            if (widget.isAnimating) _buildFloatingSymbols(),
            
            // Sign text overlay
            if (widget.signText != null) _buildSignTextOverlay(),
            
            // Language indicator
            _buildLanguageIndicator(),
          ],
        ),
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade50,
            Colors.purple.shade50,
            Colors.blue.shade100,
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
    );
  }

  Widget _buildHumanAvatar() {
    return Center(
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _breathingAnimation,
          _gestureAnimation,
          _headAnimation,
          _eyeAnimation,
          _mouthAnimation,
          _blinkAnimation,
        ]),
        builder: (context, child) {
          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001) // Perspective
              ..rotateY(_headAnimation.value * 0.05)
              ..rotateX(_breathingAnimation.value * 0.03),
            alignment: Alignment.center,
            child: _buildHumanFigure(),
          );
        },
      ),
    );
  }

  Widget _buildHumanFigure() {
    return CustomPaint(
      size: const Size(280, 400),
      painter: RealisticHumanPainter(
        breathingAnimation: _breathingAnimation,
        gestureAnimation: _gestureAnimation,
        headAnimation: _headAnimation,
        eyeAnimation: _eyeAnimation,
        mouthAnimation: _mouthAnimation,
        blinkAnimation: _blinkAnimation,
        language: widget.language,
        isListening: widget.isListening,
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
              widget.language == 'en' ? Icons.language : Icons.translate,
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

class RealisticHumanPainter extends CustomPainter {
  final Animation<double> breathingAnimation;
  final Animation<double> gestureAnimation;
  final Animation<double> headAnimation;
  final Animation<double> eyeAnimation;
  final Animation<double> mouthAnimation;
  final Animation<double> blinkAnimation;
  final String language;
  final bool isListening;

  RealisticHumanPainter({
    required this.breathingAnimation,
    required this.gestureAnimation,
    required this.headAnimation,
    required this.eyeAnimation,
    required this.mouthAnimation,
    required this.blinkAnimation,
    required this.language,
    required this.isListening,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    
    canvas.save();
    
    // Draw realistic human body
    _drawRealisticBody(canvas, size, center);
    
    // Draw realistic human head
    _drawRealisticHead(canvas, size, center);
    
    // Draw realistic face features
    _drawRealisticFace(canvas, size, center);
    
    // Draw realistic arms and hands
    _drawRealisticArms(canvas, size, center);
    
    // Draw realistic clothing
    _drawRealisticClothing(canvas, size, center);
    
    canvas.restore();
  }

  void _drawRealisticBody(Canvas canvas, Size size, Offset center) {
    // Draw torso with realistic human proportions
    final torsoWidth = size.width * 0.35;
    final torsoHeight = size.height * 0.4;
    final torsoY = center.dy + size.height * 0.1;
    
    // Create realistic skin tone
    final skinColor = _getRealisticSkinTone();
    
    // Draw torso with depth layers
    for (int i = 0; i < 4; i++) {
      final depth = i * 1.5;
      final scale = 1.0 - (i * 0.08);
      
      final paint = Paint()
        ..style = PaintingStyle.fill
        ..color = skinColor.withOpacity(1.0 - (i * 0.15))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1);
      
      // Realistic human torso shape (not rectangular)
      final torsoPath = Path();
      final topY = torsoY - torsoHeight / 2;
      final bottomY = torsoY + torsoHeight / 2;
      
      // Shoulder line (wider)
      torsoPath.moveTo(center.dx - torsoWidth * 0.6, topY);
      torsoPath.lineTo(center.dx + torsoWidth * 0.6, topY);
      
      // Right side curve
      torsoPath.quadraticBezierTo(
        center.dx + torsoWidth * 0.5, topY + torsoHeight * 0.3,
        center.dx + torsoWidth * 0.4, bottomY,
      );
      
      // Bottom curve
      torsoPath.quadraticBezierTo(
        center.dx, bottomY + torsoHeight * 0.1,
        center.dx - torsoWidth * 0.4, bottomY,
      );
      
      // Left side curve
      torsoPath.quadraticBezierTo(
        center.dx - torsoWidth * 0.5, topY + torsoHeight * 0.3,
        center.dx - torsoWidth * 0.6, topY,
      );
      
      torsoPath.close();
      
      // Apply depth transformation
      final depthPath = Path();
      final matrix = Matrix4.identity()
        ..translate(0.0, depth)
        ..scale(scale);
      
      // Transform the path
      final transformedPath = torsoPath.transform(matrix.storage);
      canvas.drawPath(transformedPath, paint);
    }
  }

  void _drawRealisticHead(Canvas canvas, Size size, Offset center) {
    final headRadius = size.width * 0.18;
    final headY = center.dy - size.height * 0.15;
    
    // Realistic skin tone
    final skinColor = _getRealisticSkinTone();
    
    // Draw head with realistic human proportions
    for (int i = 0; i < 5; i++) {
      final depth = i * 1.2;
      final scale = 1.0 - (i * 0.06);
      
      final paint = Paint()
        ..style = PaintingStyle.fill
        ..color = skinColor.withOpacity(1.0 - (i * 0.12))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1);
      
      // Realistic human head shape (oval, not perfect circle)
      final headRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx, headY + depth),
          width: headRadius * scale * 1.2, // Slightly wider
          height: headRadius * scale * 1.4, // Slightly taller
        ),
        Radius.circular(headRadius * scale * 0.9),
      );
      
      canvas.drawRRect(headRect, paint);
    }
    
    // Draw realistic hair
    _drawRealisticHair(canvas, size, center, headY, headRadius);
  }

  void _drawRealisticHair(Canvas canvas, Size size, Offset center, double headY, double headRadius) {
    final hairPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.brown.shade600;
    
    // Realistic hair shape with natural flow
    final hairPath = Path();
    final hairTop = headY - headRadius * 0.7;
    final hairBottom = headY + headRadius * 0.4;
    
    // Natural hairline
    hairPath.moveTo(center.dx - headRadius * 0.9, hairTop);
    
    // Left side curve
    hairPath.quadraticBezierTo(
      center.dx - headRadius * 0.7, hairTop - headRadius * 0.15,
      center.dx - headRadius * 0.5, hairTop - headRadius * 0.25,
    );
    
    // Top curve
    hairPath.quadraticBezierTo(
      center.dx, hairTop - headRadius * 0.3,
      center.dx + headRadius * 0.5, hairTop - headRadius * 0.25,
    );
    
    // Right side curve
    hairPath.quadraticBezierTo(
      center.dx + headRadius * 0.7, hairTop - headRadius * 0.15,
      center.dx + headRadius * 0.9, hairTop,
    );
    
    // Right side down
    hairPath.lineTo(center.dx + headRadius * 0.8, hairBottom);
    
    // Bottom curve
    hairPath.quadraticBezierTo(
      center.dx + headRadius * 0.4, hairBottom + headRadius * 0.1,
      center.dx, hairBottom + headRadius * 0.15,
    );
    
    // Left side down
    hairPath.quadraticBezierTo(
      center.dx - headRadius * 0.4, hairBottom + headRadius * 0.1,
      center.dx - headRadius * 0.8, hairBottom,
    );
    
    hairPath.close();
    
    canvas.drawPath(hairPath, hairPaint);
  }

  void _drawRealisticFace(canvas, size, center) {
    final headY = center.dy - size.height * 0.15;
    
    // Draw realistic eyes
    _drawRealisticEyes(canvas, size, center, headY);
    
    // Draw realistic nose
    _drawRealisticNose(canvas, size, center, headY);
    
    // Draw realistic mouth
    _drawRealisticMouth(canvas, size, center, headY);
    
    // Draw realistic eyebrows
    _drawRealisticEyebrows(canvas, size, center, headY);
  }

  void _drawRealisticEyes(Canvas canvas, Size size, Offset center, double headY) {
    final eyeRadius = size.width * 0.035;
    final eyeY = headY - size.height * 0.02;
    
    // Left eye
    final leftEyeCenter = Offset(
      center.dx - size.width * 0.08,
      eyeY,
    );
    
    // Right eye
    final rightEyeCenter = Offset(
      center.dx + size.width * 0.08,
      eyeY,
    );
    
    // Draw eye sockets (realistic depth)
    _drawEyeSocket(canvas, leftEyeCenter, eyeRadius);
    _drawEyeSocket(canvas, rightEyeCenter, eyeRadius);
    
    // Draw eye whites
    final whitePaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white;
    
    canvas.drawCircle(leftEyeCenter, eyeRadius, whitePaint);
    canvas.drawCircle(rightEyeCenter, eyeRadius, whitePaint);
    
    // Draw iris (realistic color)
    final irisPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.brown.shade500;
    
    final irisRadius = eyeRadius * 0.65;
    canvas.drawCircle(leftEyeCenter, irisRadius, irisPaint);
    canvas.drawCircle(rightEyeCenter, irisRadius, irisPaint);
    
    // Draw pupils with realistic animation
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
    
    // Draw realistic eye highlights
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
    
    // Apply blinking animation
    if (blinkAnimation.value > 0.5) {
      final eyelidPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = _getRealisticSkinTone();
      
      final eyelidHeight = eyeRadius * (blinkAnimation.value - 0.5) * 2;
      
      // Draw upper eyelid
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(leftEyeCenter.dx, leftEyeCenter.dy - eyeRadius / 2),
          width: eyeRadius * 1.8,
          height: eyelidHeight,
        ),
        eyelidPaint,
      );
      
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(rightEyeCenter.dx, rightEyeCenter.dy - eyeRadius / 2),
          width: eyeRadius * 1.8,
          height: eyelidHeight,
        ),
        eyelidPaint,
      );
    }
  }

  void _drawEyeSocket(Canvas canvas, Offset center, double radius) {
    final socketPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = _getRealisticSkinTone().withOpacity(0.7);
    
    // Draw socket with realistic depth
    for (int i = 0; i < 3; i++) {
      final depth = i * 1.0;
      final scale = 1.0 - (i * 0.15);
      
      final paint = Paint()
        ..style = PaintingStyle.fill
        ..color = _getRealisticSkinTone().withOpacity(0.8 - (i * 0.2));
      
      canvas.drawCircle(
        Offset(center.dx, center.dy + depth),
        radius * 1.3 * scale,
        paint,
      );
    }
  }

  void _drawRealisticNose(Canvas canvas, Size size, Offset center, double headY) {
    final noseY = headY + size.height * 0.05;
    final noseWidth = size.width * 0.06;
    
    // Realistic nose shape
    final nosePaint = Paint()
      ..style = PaintingStyle.fill
      ..color = _getRealisticSkinTone().withOpacity(0.9);
    
    // Draw nose bridge
    final nosePath = Path();
    nosePath.moveTo(center.dx, headY);
    nosePath.lineTo(center.dx, noseY);
    
    // Draw nose tip
    nosePath.lineTo(center.dx - noseWidth / 2, noseY + noseWidth);
    nosePath.lineTo(center.dx + noseWidth / 2, noseY + noseWidth);
    nosePath.close();
    
    canvas.drawPath(nosePath, nosePaint);
  }

  void _drawRealisticMouth(Canvas canvas, Size size, Offset center, double headY) {
    final mouthY = headY + size.height * 0.12;
    final mouthWidth = size.width * 0.14;
    
    // Draw realistic lips
    final lipsPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.pink.shade400;
    
    // Upper lip (realistic curve)
    final upperLipPath = Path();
    upperLipPath.moveTo(center.dx - mouthWidth / 2, mouthY);
    
    // Natural lip curve
    upperLipPath.quadraticBezierTo(
      center.dx, mouthY - mouthWidth * 0.3,
      center.dx + mouthWidth / 2, mouthY,
    );
    
    upperLipPath.quadraticBezierTo(
      center.dx, mouthY + mouthWidth * 0.2,
      center.dx - mouthWidth / 2, mouthY,
    );
    
    canvas.drawPath(upperLipPath, lipsPaint);
    
    // Lower lip (fuller)
    final lowerLipPath = Path();
    lowerLipPath.moveTo(center.dx - mouthWidth / 2, mouthY);
    
    lowerLipPath.quadraticBezierTo(
      center.dx, mouthY + mouthWidth * 0.4,
      center.dx + mouthWidth / 2, mouthY,
    );
    
    lowerLipPath.quadraticBezierTo(
      center.dx, mouthY - mouthWidth * 0.2,
      center.dx - mouthWidth / 2, mouthY,
    );
    
    canvas.drawPath(lowerLipPath, lipsPaint);
    
    // Mouth opening animation
    if (mouthAnimation.value > 0.5) {
      final openingPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = Colors.black.withOpacity(0.4);
      
      final openingHeight = mouthWidth * 0.3 * (mouthAnimation.value - 0.5) * 2;
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(center.dx, mouthY),
          width: mouthWidth * 0.7,
          height: openingHeight,
        ),
        openingPaint,
      );
    }
  }

  void _drawRealisticEyebrows(Canvas canvas, Size size, Offset center, double headY) {
    final eyebrowY = headY - size.height * 0.08;
    final eyebrowWidth = size.width * 0.06;
    
    final eyebrowPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.brown.shade800
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    
    // Left eyebrow
    final leftEyebrowPath = Path();
    leftEyebrowPath.moveTo(center.dx - size.width * 0.12, eyebrowY);
    leftEyebrowPath.quadraticBezierTo(
      center.dx - size.width * 0.08, eyebrowY - eyebrowWidth * 0.3,
      center.dx - size.width * 0.04, eyebrowY,
    );
    
    canvas.drawPath(leftEyebrowPath, eyebrowPaint);
    
    // Right eyebrow
    final rightEyebrowPath = Path();
    rightEyebrowPath.moveTo(center.dx + size.width * 0.04, eyebrowY);
    rightEyebrowPath.quadraticBezierTo(
      center.dx + size.width * 0.08, eyebrowY - eyebrowWidth * 0.3,
      center.dx + size.width * 0.12, eyebrowY,
    );
    
    canvas.drawPath(rightEyebrowPath, eyebrowPaint);
  }

  void _drawRealisticArms(Canvas canvas, Size size, Offset center) {
    final armWidth = size.width * 0.08;
    final armLength = size.height * 0.25;
    
    // Left arm (signing arm)
    final leftShoulder = Offset(
      center.dx - size.width * 0.3,
      center.dy - size.height * 0.05,
    );
    
    final leftElbow = Offset(
      center.dx - size.width * 0.4 + (math.sin(gestureAnimation.value * math.pi) * 12),
      center.dy - size.height * 0.15 + (math.cos(gestureAnimation.value * math.pi) * 10),
    );
    
    final leftWrist = Offset(
      center.dx - size.width * 0.45 + (math.sin(gestureAnimation.value * math.pi) * 18),
      center.dy - size.height * 0.25 + (math.cos(gestureAnimation.value * math.pi) * 12),
    );
    
    // Right arm
    final rightShoulder = Offset(
      center.dx + size.width * 0.3,
      center.dy - size.height * 0.05,
    );
    
    final rightElbow = Offset(
      center.dx + size.width * 0.4,
      center.dy - size.height * 0.15,
    );
    
    final rightWrist = Offset(
      center.dx + size.width * 0.45,
      center.dy - size.height * 0.2,
    );
    
    // Draw arms with realistic human proportions
    _drawRealisticArmSegment(canvas, leftShoulder, leftElbow, armWidth, 'left');
    _drawRealisticArmSegment(canvas, leftElbow, leftWrist, armWidth * 0.85, 'left');
    _drawRealisticArmSegment(canvas, rightShoulder, rightElbow, armWidth, 'right');
    _drawRealisticArmSegment(canvas, rightElbow, rightWrist, armWidth * 0.85, 'right');
    
    // Draw realistic hands
    _drawRealisticHand(canvas, leftWrist, armWidth * 0.7, 'left');
    _drawRealisticHand(canvas, rightWrist, armWidth * 0.7, 'right');
  }

  void _drawRealisticArmSegment(Canvas canvas, Offset start, Offset end, double width, String side) {
    final skinColor = _getRealisticSkinTone();
    
    // Draw arm segment with realistic depth
    for (int i = 0; i < 3; i++) {
      final depth = i * 1.0;
      final scale = 1.0 - (i * 0.1);
      
      final armPaint = Paint()
        ..style = PaintingStyle.stroke
        ..color = skinColor.withOpacity(1.0 - (i * 0.2))
        ..strokeWidth = width * scale
        ..strokeCap = StrokeCap.round;
      
      canvas.drawLine(
        Offset(start.dx, start.dy + depth),
        Offset(end.dx, end.dy + depth),
        armPaint,
      );
    }
    
    // Draw realistic joints
    final jointPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = skinColor;
    
    final jointRadius = width * 0.6;
    canvas.drawCircle(start, jointRadius, jointPaint);
    canvas.drawCircle(end, jointRadius, jointPaint);
  }

  void _drawRealisticHand(Canvas canvas, Offset center, double size, String side) {
    final skinColor = _getRealisticSkinTone();
    
    // Draw hand with realistic human shape
    for (int i = 0; i < 3; i++) {
      final depth = i * 1.0;
      final scale = 1.0 - (i * 0.1);
      
      final handPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = skinColor.withOpacity(1.0 - (i * 0.2));
      
      // Realistic hand shape (oval, not perfect circle)
      final handRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx, center.dy + depth),
          width: size * scale * 1.2,
          height: size * scale * 1.4,
        ),
        Radius.circular(size * scale * 0.8),
      );
      
      canvas.drawRRect(handRect, handPaint);
    }
    
    // Add sign language symbols around the signing hand
    if (side == 'left') {
      _drawSignSymbols(canvas, center);
    }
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
      _drawEnglishSignSymbols(canvas, handPosition, symbolPaint, symbolFillPaint);
    } else {
      _drawArabicSignSymbols(canvas, handPosition, symbolPaint, symbolFillPaint);
    }
  }

  void _drawEnglishSignSymbols(Canvas canvas, Offset position, Paint paint, Paint fillPaint) {
    final symbols = ['A', 'B', 'C', 'D'];
    
    for (int i = 0; i < symbols.length; i++) {
      final angle = (i * math.pi * 2) / symbols.length;
      final radius = 35.0;
      final offset = Offset(
        position.dx + math.cos(angle) * radius,
        position.dy + math.sin(angle) * radius,
      );
      
      canvas.drawCircle(offset, 12, fillPaint);
      canvas.drawCircle(offset, 12, paint);
      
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
      final radius = 35.0;
      final offset = Offset(
        position.dx + math.cos(angle) * radius,
        position.dy + math.sin(angle) * radius,
      );
      
      canvas.drawCircle(offset, 12, fillPaint);
      canvas.drawCircle(offset, 12, paint);
      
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
    // Draw realistic shirt collar
    final collarPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white.withOpacity(0.95);
    
    final collarRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy - size.height * 0.12),
        width: size.width * 0.3,
        height: size.height * 0.06,
      ),
      const Radius.circular(12),
    );
    
    canvas.drawRRect(collarRect, collarPaint);
    
    // Draw realistic shirt
    final shirtPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.blue.shade600;
    
    final shirtRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + size.height * 0.15),
        width: size.width * 0.4,
        height: size.height * 0.35,
      ),
      const Radius.circular(25),
    );
    
    canvas.drawRRect(shirtRect, shirtPaint);
    
    // Draw realistic shirt buttons
    final buttonPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white;
    
    for (int i = 0; i < 3; i++) {
      final buttonY = center.dy - size.height * 0.02 + (i * size.height * 0.08);
      canvas.drawCircle(
        Offset(center.dx, buttonY),
        3,
        buttonPaint,
      );
    }
  }

  Color _getRealisticSkinTone() {
    // Return a realistic human skin tone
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
      
      canvas.drawCircle(offset, 8, paint);
      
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