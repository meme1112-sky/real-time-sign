import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:async';

class Fallback2DAvatar extends StatefulWidget {
  final String? signText;
  final String language;
  final bool isAnimating;
  final bool isListening;
  final String selectedAvatar;

  const Fallback2DAvatar({
    super.key,
    this.signText,
    required this.language,
    this.isAnimating = false,
    this.isListening = false,
    required this.selectedAvatar,
  });

  @override
  State<Fallback2DAvatar> createState() => _Fallback2DAvatarState();
}

class _Fallback2DAvatarState extends State<Fallback2DAvatar>
    with TickerProviderStateMixin {
  late AnimationController _breathingController;
  late AnimationController _gestureController;
  late AnimationController _headController;
  late AnimationController _eyeController;
  late AnimationController _blinkController;
  
  late Animation<double> _breathingAnimation;
  late Animation<double> _gestureAnimation;
  late Animation<double> _headAnimation;
  late Animation<double> _eyeAnimation;
  late Animation<double> _blinkAnimation;

  @override
  void initState() {
    super.initState();
    
    // Initialize animation controllers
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

    _blinkAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _blinkController,
      curve: Curves.easeInOut,
    ));

    // Start animations
    _breathingController.repeat(reverse: true);
    _headController.repeat();
    _eyeController.repeat(reverse: true);
    
    // Blink every 3-5 seconds
    Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        _blinkController.forward().then((_) => _blinkController.reverse());
      }
    });

    // Start gesture animation if animating
    if (widget.isAnimating) {
      _gestureController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(Fallback2DAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.isAnimating != oldWidget.isAnimating) {
      if (widget.isAnimating) {
        _gestureController.repeat(reverse: true);
      } else {
        _gestureController.stop();
      }
    }
  }

  @override
  void dispose() {
    _breathingController.dispose();
    _gestureController.dispose();
    _headController.dispose();
    _eyeController.dispose();
    _blinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: 400,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _breathingController,
          _gestureController,
          _headController,
          _eyeController,
          _blinkController,
        ]),
        builder: (context, child) {
          return CustomPaint(
            painter: _getAvatarPainter(),
            size: Size.infinite,
          );
        },
      ),
    );
  }

  CustomPainter _getAvatarPainter() {
    switch (widget.selectedAvatar) {
      case 'human':
        return HumanAvatarPainter(
          breathingAnimation: _breathingAnimation,
          gestureAnimation: _gestureAnimation,
          headAnimation: _headAnimation,
          eyeAnimation: _eyeAnimation,
          blinkAnimation: _blinkAnimation,
          language: widget.language,
          isAnimating: widget.isAnimating,
        );
      case 'bird':
        return BirdAvatarPainter(
          breathingAnimation: _breathingAnimation,
          gestureAnimation: _gestureAnimation,
          headAnimation: _headAnimation,
          language: widget.language,
          isAnimating: widget.isAnimating,
        );
      case 'robot':
        return RobotAvatarPainter(
          breathingAnimation: _breathingAnimation,
          gestureAnimation: _gestureAnimation,
          headAnimation: _headAnimation,
          language: widget.language,
          isAnimating: widget.isAnimating,
        );
      case 'animal':
        return AnimalAvatarPainter(
          breathingAnimation: _breathingAnimation,
          gestureAnimation: _gestureAnimation,
          headAnimation: _headAnimation,
          language: widget.language,
          isAnimating: widget.isAnimating,
        );
      case 'fantasy':
        return FantasyAvatarPainter(
          breathingAnimation: _breathingAnimation,
          gestureAnimation: _gestureAnimation,
          headAnimation: _headAnimation,
          language: widget.language,
          isAnimating: widget.isAnimating,
        );
      default:
        return HumanAvatarPainter(
          breathingAnimation: _breathingAnimation,
          gestureAnimation: _gestureAnimation,
          headAnimation: _headAnimation,
          eyeAnimation: _eyeAnimation,
          blinkAnimation: _blinkAnimation,
          language: widget.language,
          isAnimating: widget.isAnimating,
        );
    }
  }
}

// Human Avatar Painter
class HumanAvatarPainter extends CustomPainter {
  final Animation<double> breathingAnimation;
  final Animation<double> gestureAnimation;
  final Animation<double> headAnimation;
  final Animation<double> eyeAnimation;
  final Animation<double> blinkAnimation;
  final String language;
  final bool isAnimating;

  HumanAvatarPainter({
    required this.breathingAnimation,
    required this.gestureAnimation,
    required this.headAnimation,
    required this.eyeAnimation,
    required this.blinkAnimation,
    required this.language,
    required this.isAnimating,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    
    // Apply breathing effect
    final breathingScale = 1.0 + (breathingAnimation.value * 0.05);
    canvas.save();
    canvas.scale(breathingScale);
    
    // Draw human avatar
    _drawHead(canvas, size, center);
    _drawBody(canvas, size, center);
    _drawArms(canvas, size, center);
    _drawHands(canvas, size, center);
    _drawLegs(canvas, size, center);
    _drawFeet(canvas, size, center);
    _drawFloatingSymbols(canvas, size);
    
    canvas.restore();
  }

  void _drawHead(Canvas canvas, Size size, Offset center) {
    final headRadius = size.width * 0.15;
    final headY = center.dy - size.height * 0.2;
    
    // Head shadow
    final shadowPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.black.withOpacity(0.1);
    
    canvas.drawCircle(
      Offset(center.dx + 3, headY + 3),
      headRadius,
      shadowPaint,
    );
    
    // Main head (realistic skin tone)
    final headPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.orange.shade200;
    
    canvas.drawCircle(
      Offset(center.dx, headY),
      headRadius,
      headPaint,
    );
    
    // Head outline
    final outlinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.brown.shade600.withOpacity(0.3)
      ..strokeWidth = 1;
    
    canvas.drawCircle(
      Offset(center.dx, headY),
      headRadius,
      outlinePaint,
    );
    
    // Draw facial features
    _drawEyes(canvas, size, center, headY);
    _drawNose(canvas, size, center, headY);
    _drawMouth(canvas, size, center, headY);
    _drawHair(canvas, size, center, headY);
  }

  void _drawEyes(Canvas canvas, Size size, Offset center, double headY) {
    final eyeY = headY - size.height * 0.02;
    final eyeSpacing = size.width * 0.08;
    
    // Left eye
    _drawSingleEye(canvas, center.dx - eyeSpacing, eyeY, size);
    
    // Right eye
    _drawSingleEye(canvas, center.dx + eyeSpacing, eyeY, size);
  }

  void _drawSingleEye(Canvas canvas, double x, double y, Size size) {
    final eyeRadius = size.width * 0.025;
    
    // Eye socket shadow
    final socketPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.brown.shade400.withOpacity(0.3);
    
    canvas.drawCircle(Offset(x, y), eyeRadius * 1.2, socketPaint);
    
    // White of the eye
    final whitePaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white;
    
    canvas.drawCircle(Offset(x, y), eyeRadius, whitePaint);
    
    // Eye outline
    final outlinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.brown.shade600
      ..strokeWidth = 1;
    
    canvas.drawCircle(Offset(x, y), eyeRadius, outlinePaint);
    
    // Iris
    final irisRadius = eyeRadius * 0.6;
    final irisPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.brown.shade600;
    
    canvas.drawCircle(Offset(x, y), irisRadius, irisPaint);
    
    // Pupil
    final pupilRadius = irisRadius * 0.5;
    final pupilPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.black;
    
    canvas.drawCircle(Offset(x, y), pupilRadius, pupilPaint);
    
    // Eye highlight
    final highlightRadius = pupilRadius * 0.3;
    final highlightPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white;
    
    canvas.drawCircle(
      Offset(x - pupilRadius * 0.3, y - pupilRadius * 0.3),
      highlightRadius,
      highlightPaint,
    );
    
    // Blinking animation
    if (blinkAnimation.value > 0.5) {
      final eyelidPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = Colors.orange.shade200;
      
      final blinkHeight = eyeRadius * blinkAnimation.value * 2;
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(x, y),
          width: eyeRadius * 2,
          height: blinkHeight,
        ),
        eyelidPaint,
      );
    }
  }

  void _drawNose(Canvas canvas, Size size, Offset center, double headY) {
    final noseY = headY + size.height * 0.05;
    final noseWidth = size.width * 0.03;
    
    // Nose bridge
    final bridgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.brown.shade600.withOpacity(0.5)
      ..strokeWidth = 2;
    
    final bridgePath = Path();
    bridgePath.moveTo(center.dx, headY - size.height * 0.02);
    bridgePath.lineTo(center.dx, noseY);
    canvas.drawPath(bridgePath, bridgePaint);
    
    // Nose tip
    final tipPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.orange.shade200;
    
    canvas.drawCircle(
      Offset(center.dx, noseY),
      noseWidth,
      tipPaint,
    );
  }

  void _drawMouth(Canvas canvas, Size size, Offset center, double headY) {
    final mouthY = headY + size.height * 0.12;
    final mouthWidth = size.width * 0.12;
    
    // Lips
    final lipsPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.pink.shade400;
    
    // Upper lip
    final upperLipPath = Path();
    upperLipPath.moveTo(center.dx - mouthWidth / 2, mouthY);
    upperLipPath.quadraticBezierTo(
      center.dx, mouthY - mouthWidth * 0.2,
      center.dx + mouthWidth / 2, mouthY,
    );
    canvas.drawPath(upperLipPath, lipsPaint);
    
    // Lower lip
    final lowerLipPath = Path();
    lowerLipPath.moveTo(center.dx - mouthWidth / 2, mouthY);
    lowerLipPath.quadraticBezierTo(
      center.dx, mouthY + mouthWidth * 0.3,
      center.dx + mouthWidth / 2, mouthY,
    );
    canvas.drawPath(lowerLipPath, lipsPaint);
  }

  void _drawHair(Canvas canvas, Size size, Offset center, double headY) {
    final hairY = headY - size.height * 0.15;
    final hairRadius = size.width * 0.18;
    
    // Hair shadow
    final shadowPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.black.withOpacity(0.1);
    
    canvas.drawCircle(
      Offset(center.dx + 2, hairY + 2),
      hairRadius,
      shadowPaint,
    );
    
    // Main hair
    final hairPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.brown.shade800;
    
    canvas.drawCircle(
      Offset(center.dx, hairY),
      hairRadius,
      hairPaint,
    );
    
    // Hair texture
    final strandPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.brown.shade900
      ..strokeWidth = 1;
    
    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4) + headAnimation.value;
      final startX = center.dx + math.cos(angle) * hairRadius * 0.3;
      final startY = hairY + math.sin(angle) * hairRadius * 0.3;
      final endX = center.dx + math.cos(angle) * hairRadius * 0.8;
      final endY = hairY + math.sin(angle) * hairRadius * 0.8;
      
      canvas.drawLine(
        Offset(startX, startY),
        Offset(endX, endY),
        strandPaint,
      );
    }
  }

  void _drawBody(Canvas canvas, Size size, Offset center) {
    final bodyY = center.dy - size.height * 0.05;
    final bodyWidth = size.width * 0.25;
    final bodyHeight = size.height * 0.25;
    
    // Body shadow
    final shadowPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.black.withOpacity(0.1);
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx + 3, bodyY + 3),
          width: bodyWidth,
          height: bodyHeight,
        ),
        Radius.circular(20),
      ),
      shadowPaint,
    );
    
    // Main body (shirt)
    final shirtPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.blue.shade600;
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx, bodyY),
          width: bodyWidth,
          height: bodyHeight,
        ),
        Radius.circular(20),
      ),
      shirtPaint,
    );
    
    // Shirt outline
    final outlinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.blue.shade800
      ..strokeWidth = 2;
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx, bodyY),
          width: bodyWidth,
          height: bodyHeight,
        ),
        Radius.circular(20),
      ),
      outlinePaint,
    );
    
    // Shirt buttons
    for (int i = 0; i < 3; i++) {
      final buttonY = bodyY - bodyHeight * 0.3 + (i * bodyHeight * 0.3);
      
      final buttonPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = Colors.white;
      
      canvas.drawCircle(
        Offset(center.dx, buttonY),
        4,
        buttonPaint,
      );
      
      final buttonOutlinePaint = Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.blue.shade800
        ..strokeWidth = 1;
      
      canvas.drawCircle(
        Offset(center.dx, buttonY),
        4,
        buttonOutlinePaint,
      );
    }
  }

  void _drawArms(Canvas canvas, Size size, Offset center) {
    final armY = center.dy - size.height * 0.1;
    final armLength = size.height * 0.2;
    final armWidth = size.width * 0.04;
    
    // Left arm
    _drawSingleArm(canvas, center.dx - size.width * 0.15, armY, armLength, armWidth, -0.3);
    
    // Right arm
    _drawSingleArm(canvas, center.dx + size.width * 0.15, armY, armLength, armWidth, 0.3);
  }

  void _drawSingleArm(Canvas canvas, double x, double y, double length, double width, double angle) {
    // Apply gesture animation
    final gestureAngle = angle + (gestureAnimation.value * 0.5);
    
    // Draw arm with rounded ends
    final armPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.orange.shade200
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    
    final armPath = Path();
    armPath.moveTo(x, y);
    armPath.lineTo(
      x + math.cos(gestureAngle) * length,
      y + math.sin(gestureAngle) * length,
    );
    
    canvas.drawPath(armPath, armPaint);
    
    // Arm shadow
    final shadowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.black.withOpacity(0.2)
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    
    final shadowPath = Path();
    shadowPath.moveTo(x + 2, y + 2);
    shadowPath.lineTo(
      x + 2 + math.cos(gestureAngle) * length,
      y + 2 + math.sin(gestureAngle) * length,
    );
    
    canvas.drawPath(shadowPath, shadowPaint);
  }

  void _drawHands(Canvas canvas, Size size, Offset center) {
    final handY = center.dy + size.height * 0.1;
    final handRadius = size.width * 0.03;
    
    // Left hand
    _drawSingleHand(canvas, center.dx - size.width * 0.15, handY, handRadius);
    
    // Right hand
    _drawSingleHand(canvas, center.dx + size.width * 0.15, handY, handRadius);
  }

  void _drawSingleHand(Canvas canvas, double x, double y, double radius) {
    // Hand shadow
    final shadowPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.black.withOpacity(0.1);
    
    canvas.drawCircle(
      Offset(x + 2, y + 2),
      radius,
      shadowPaint,
    );
    
    // Main hand
    final handPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.orange.shade200;
    
    canvas.drawCircle(
      Offset(x, y),
      radius,
      handPaint,
    );
    
    // Hand outline
    final outlinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.brown.shade600.withOpacity(0.5)
      ..strokeWidth = 1;
    
    canvas.drawCircle(
      Offset(x, y),
      radius,
      outlinePaint,
    );
  }

  void _drawLegs(Canvas canvas, Size size, Offset center) {
    final legY = center.dy + size.height * 0.15;
    final legLength = size.height * 0.15;
    final legWidth = size.width * 0.05;
    
    // Left leg
    _drawSingleLeg(canvas, center.dx - size.width * 0.08, legY, legLength, legWidth);
    
    // Right leg
    _drawSingleLeg(canvas, center.dx + size.width * 0.08, legY, legLength, legWidth);
  }

  void _drawSingleLeg(Canvas canvas, double x, double y, double length, double width) {
    // Leg shadow
    final shadowPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.black.withOpacity(0.1);
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x + 2, y + length / 2 + 2),
          width: width,
          height: length,
        ),
        Radius.circular(width / 2),
      ),
      shadowPaint,
    );
    
    // Main leg
    final legPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.blue.shade800;
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x, y + length / 2),
          width: width,
          height: length,
        ),
        Radius.circular(width / 2),
      ),
      legPaint,
    );
  }

  void _drawFeet(Canvas canvas, Size size, Offset center) {
    final footY = center.dy + size.height * 0.3;
    final footWidth = size.width * 0.06;
    final footHeight = size.height * 0.04;
    
    // Left foot
    _drawSingleFoot(canvas, center.dx - size.width * 0.08, footY, footWidth, footHeight);
    
    // Right foot
    _drawSingleFoot(canvas, center.dx + size.width * 0.08, footY, footWidth, footHeight);
  }

  void _drawSingleFoot(Canvas canvas, double x, double y, double width, double height) {
    // Foot shadow
    final shadowPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.black.withOpacity(0.1);
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x + 2, y + 2),
          width: width,
          height: height,
        ),
        Radius.circular(height / 2),
      ),
      shadowPaint,
    );
    
    // Main foot
    final footPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.brown.shade600;
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x, y),
          width: width,
          height: height,
        ),
        Radius.circular(height / 2),
      ),
      footPaint,
    );
  }

  void _drawFloatingSymbols(Canvas canvas, Size size) {
    final symbols = language == 'en' 
        ? ['A', 'B', 'C', 'D', 'E']
        : ['أ', 'ب', 'ت', 'ث', 'ج'];
    
    for (int i = 0; i < symbols.length; i++) {
      final angle = (i * math.pi * 2) / symbols.length + headAnimation.value;
      final radius = 60.0 + (i * 8.0);
      final x = size.width / 2 + math.cos(angle) * radius;
      final y = size.height / 2 + math.sin(angle) * radius;
      
      // Symbol background
      final bgPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = Colors.orange.shade400.withOpacity(0.8);
      
      canvas.drawCircle(Offset(x, y), 12, bgPaint);
      
      // Symbol outline
      final outlinePaint = Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.orange.shade600
        ..strokeWidth = 2;
      
      canvas.drawCircle(Offset(x, y), 12, outlinePaint);
      
      // Symbol text
      final textPainter = TextPainter(
        text: TextSpan(
          text: symbols[i],
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: language == 'en' ? TextDirection.ltr : TextDirection.rtl,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, y - textPainter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Bird Avatar Painter (simplified)
class BirdAvatarPainter extends CustomPainter {
  final Animation<double> breathingAnimation;
  final Animation<double> gestureAnimation;
  final Animation<double> headAnimation;
  final String language;
  final bool isAnimating;

  BirdAvatarPainter({
    required this.breathingAnimation,
    required this.gestureAnimation,
    required this.headAnimation,
    required this.language,
    required this.isAnimating,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    
    // Draw bird avatar (simplified)
    final birdPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.blue.shade400;
    
    // Bird body
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: size.width * 0.3,
        height: size.height * 0.4,
      ),
      birdPaint,
    );
    
    // Bird head
    canvas.drawCircle(
      Offset(center.dx, center.dy - size.height * 0.15),
      size.width * 0.12,
      birdPaint,
    );
    
    // Beak
    final beakPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.orange.shade600;
    
    canvas.drawTriangle(
      canvas,
      Offset(center.dx, center.dy - size.height * 0.15),
      size.width * 0.08,
      beakPaint,
    );
    
    // Wings
    final wingPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.blue.shade300;
    
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx - size.width * 0.2, center.dy),
        width: size.width * 0.15,
        height: size.height * 0.2,
      ),
      wingPaint,
    );
    
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx + size.width * 0.2, center.dy),
        width: size.width * 0.15,
        height: size.height * 0.2,
      ),
      wingPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Robot Avatar Painter (simplified)
class RobotAvatarPainter extends CustomPainter {
  final Animation<double> breathingAnimation;
  final Animation<double> gestureAnimation;
  final Animation<double> headAnimation;
  final String language;
  final bool isAnimating;

  RobotAvatarPainter({
    required this.breathingAnimation,
    required this.gestureAnimation,
    required this.headAnimation,
    required this.language,
    required this.isAnimating,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    
    // Draw robot avatar (simplified)
    final robotPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.grey.shade600;
    
    // Robot head
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy - size.height * 0.2),
        width: size.width * 0.25,
        height: size.height * 0.25,
      ),
      robotPaint,
    );
    
    // Robot body
    canvas.drawRect(
      Rect.fromCenter(
        center: center,
        width: size.width * 0.3,
        height: size.height * 0.3,
      ),
      robotPaint,
    );
    
    // Robot eyes
    final eyePaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.blue.shade400;
    
    canvas.drawCircle(
      Offset(center.dx - size.width * 0.08, center.dy - size.height * 0.2),
      size.width * 0.04,
      eyePaint,
    );
    
    canvas.drawCircle(
      Offset(center.dx + size.width * 0.08, center.dy - size.height * 0.2),
      size.width * 0.04,
      eyePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Animal Avatar Painter (simplified)
class AnimalAvatarPainter extends CustomPainter {
  final Animation<double> breathingAnimation;
  final Animation<double> gestureAnimation;
  final Animation<double> headAnimation;
  final String language;
  final bool isAnimating;

  AnimalAvatarPainter({
    required this.breathingAnimation,
    required this.gestureAnimation,
    required this.headAnimation,
    required this.language,
    required this.isAnimating,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    
    // Draw animal avatar (simplified)
    final animalPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.brown.shade400;
    
    // Animal body
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: size.width * 0.35,
        height: size.height * 0.4,
      ),
      animalPaint,
    );
    
    // Animal head
    canvas.drawCircle(
      Offset(center.dx, center.dy - size.height * 0.15),
      size.width * 0.15,
      animalPaint,
    );
    
    // Animal ears
    final earPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.brown.shade300;
    
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx - size.width * 0.08, center.dy - size.height * 0.25),
        width: size.width * 0.06,
        height: size.height * 0.08,
      ),
      earPaint,
    );
    
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx + size.width * 0.08, center.dy - size.height * 0.25),
        width: size.width * 0.06,
        height: size.height * 0.08,
      ),
      earPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Fantasy Avatar Painter (simplified)
class FantasyAvatarPainter extends CustomPainter {
  final Animation<double> breathingAnimation;
  final Animation<double> gestureAnimation;
  final Animation<double> headAnimation;
  final String language;
  final bool isAnimating;

  FantasyAvatarPainter({
    required this.breathingAnimation,
    required this.gestureAnimation,
    required this.headAnimation,
    required this.language,
    required this.isAnimating,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    
    // Draw fantasy avatar (simplified)
    final fantasyPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.purple.shade400;
    
    // Fantasy body
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: size.width * 0.3,
        height: size.height * 0.4,
      ),
      fantasyPaint,
    );
    
    // Fantasy head
    canvas.drawCircle(
      Offset(center.dx, center.dy - size.height * 0.15),
      size.width * 0.15,
      fantasyPaint,
    );
    
    // Magic aura
    final auraPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.yellow.shade400
      ..strokeWidth = 3;
    
    canvas.drawCircle(
      Offset(center.dx, center.dy),
      size.width * 0.25,
      auraPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Helper extension for drawing triangles
extension CanvasExtension on Canvas {
  void drawTriangle(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path();
    path.moveTo(center.dx, center.dy - size / 2);
    path.lineTo(center.dx - size / 2, center.dy + size / 2);
    path.lineTo(center.dx + size / 2, center.dy + size / 2);
    path.close();
    canvas.drawPath(path, paint);
  }
} 