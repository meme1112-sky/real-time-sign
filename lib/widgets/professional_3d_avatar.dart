import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math' as math;

class Professional3DAvatar extends StatefulWidget {
  final String? signText;
  final String language;
  final bool isAnimating;
  final bool isListening;

  const Professional3DAvatar({
    super.key,
    this.signText,
    required this.language,
    this.isAnimating = false,
    this.isListening = false,
  });

  @override
  State<Professional3DAvatar> createState() => _Professional3DAvatarState();
}

class _Professional3DAvatarState extends State<Professional3DAvatar>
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
  }

  @override
  void didUpdateWidget(Professional3DAvatar oldWidget) {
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
            // 3D Background with depth
            _build3DBackground(),
            
            // Main 3D Avatar
            _build3DAvatar(),
            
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

  Widget _build3DBackground() {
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
      child: CustomPaint(
        painter: DepthPatternPainter(),
      ),
    );
  }

  Widget _build3DAvatar() {
    return Center(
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
            child: _buildAvatarFigure(),
          );
        },
      ),
    );
  }

  Widget _buildAvatarFigure() {
    return CustomPaint(
      size: const Size(250, 350),
      painter: ProfessionalAvatarPainter(
        breathingAnimation: _breathingAnimation,
        gestureAnimation: _gestureAnimation,
        headAnimation: _headAnimation,
        eyeAnimation: _eyeAnimation,
        mouthAnimation: _mouthAnimation,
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
      ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.3, end: 0),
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
            // Flag icon
            Container(
              width: 20,
              height: 15,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: widget.language == 'en'
                    ? _buildUKFlag()
                    : _buildSaudiFlag(),
              ),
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
      ).animate().fadeIn(duration: 800.ms).scale(begin: const Offset(0.8, 0.8)),
    );
  }

  Widget _buildUKFlag() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.blue.shade700,
        border: Border.all(color: Colors.white, width: 1),
      ),
      child: CustomPaint(
        painter: UKFlagPainter(),
      ),
    );
  }

  Widget _buildSaudiFlag() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.green.shade600,
        border: Border.all(color: Colors.white, width: 1),
      ),
      child: CustomPaint(
        painter: SaudiFlagPainter(),
      ),
    );
  }
}

class ProfessionalAvatarPainter extends CustomPainter {
  final Animation<double> breathingAnimation;
  final Animation<double> gestureAnimation;
  final Animation<double> headAnimation;
  final Animation<double> eyeAnimation;
  final Animation<double> mouthAnimation;
  final String language;
  final bool isListening;

  ProfessionalAvatarPainter({
    required this.breathingAnimation,
    required this.gestureAnimation,
    required this.headAnimation,
    required this.eyeAnimation,
    required this.mouthAnimation,
    required this.language,
    required this.isListening,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    
    // Enable anti-aliasing
    canvas.save();
    
    // Draw 3D body with depth
    _draw3DBody(canvas, size, center);
    
    // Draw 3D head with animations
    _draw3DHead(canvas, size, center);
    
    // Draw animated eyes
    _drawAnimatedEyes(canvas, size, center);
    
    // Draw animated mouth
    _drawAnimatedMouth(canvas, size, center);
    
    // Draw 3D arms with gestures
    _draw3DArms(canvas, size, center);
    
    // Draw hands with sign language
    _drawSigningHands(canvas, size, center);
    
    // Draw clothing details
    _drawClothingDetails(canvas, size, center);
    
    canvas.restore();
  }

  void _draw3DBody(Canvas canvas, Size size, Offset center) {
    final bodyHeight = size.height * 0.6;
    final bodyWidth = size.width * 0.4;
    
    // Create 3D effect with multiple layers
    for (int i = 0; i < 5; i++) {
      final depth = i * 2.0;
      final scale = 1.0 - (i * 0.05);
      
      final paint = Paint()
        ..style = PaintingStyle.fill
        ..color = Colors.blue.shade600.withOpacity(1.0 - (i * 0.15))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1);
      
      final bodyRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx, center.dy + depth),
          width: bodyWidth * scale,
          height: bodyHeight * scale,
        ),
        Radius.circular(bodyWidth * 0.3 * scale),
      );
      
      canvas.drawRRect(bodyRect, paint);
    }
  }

  void _draw3DHead(Canvas canvas, Size size, Offset center) {
    final headRadius = size.width * 0.15;
    final headY = center.dy - size.height * 0.25;
    
    // 3D head with multiple layers
    for (int i = 0; i < 4; i++) {
      final depth = i * 1.5;
      final scale = 1.0 - (i * 0.08);
      
      final paint = Paint()
        ..style = PaintingStyle.fill
        ..color = Colors.blue.shade500.withOpacity(1.0 - (i * 0.2))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1);
      
      final headCenter = Offset(
        center.dx + (math.sin(headAnimation.value) * 3),
        headY + depth,
      );
      
      canvas.drawCircle(headCenter, headRadius * scale, paint);
    }
  }

  void _drawAnimatedEyes(Canvas canvas, Size size, Offset center) {
    final headY = center.dy - size.height * 0.25;
    final eyeRadius = size.width * 0.04;
    
    // Eye sockets
    final socketPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.blue.shade400;
    
    // Left eye
    final leftEyeCenter = Offset(
      center.dx - size.width * 0.08,
      headY - size.height * 0.02,
    );
    canvas.drawCircle(leftEyeCenter, eyeRadius * 1.2, socketPaint);
    
    // Right eye
    final rightEyeCenter = Offset(
      center.dx + size.width * 0.08,
      headY - size.height * 0.02,
    );
    canvas.drawCircle(rightEyeCenter, eyeRadius * 1.2, socketPaint);
    
    // Pupils with animation
    final pupilPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.black;
    
    final pupilOffset = math.sin(eyeAnimation.value * math.pi) * 2;
    
    canvas.drawCircle(
      Offset(leftEyeCenter.dx + pupilOffset, leftEyeCenter.dy),
      eyeRadius * 0.6,
      pupilPaint,
    );
    
    canvas.drawCircle(
      Offset(rightEyeCenter.dx + pupilOffset, rightEyeCenter.dy),
      eyeRadius * 0.6,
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

  void _drawAnimatedMouth(Canvas canvas, Size size, Offset center) {
    final headY = center.dy - size.height * 0.25;
    final mouthWidth = size.width * 0.12;
    final mouthHeight = size.height * 0.04;
    
    final mouthPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.black
      ..strokeWidth = 2;
    
    final mouthCenter = Offset(center.dx, headY + size.height * 0.08);
    
    // Animated mouth shape
    final mouthCurve = math.sin(mouthAnimation.value * math.pi);
    final currentHeight = mouthHeight * (0.5 + mouthCurve * 0.5);
    
    canvas.drawArc(
      Rect.fromCenter(
        center: mouthCenter,
        width: mouthWidth,
        height: currentHeight,
      ),
      0,
      math.pi,
      false,
      mouthPaint,
    );
  }

  void _draw3DArms(Canvas canvas, Size size, Offset center) {
    final armWidth = size.width * 0.08;
    final armLength = size.height * 0.25;
    
    // Left arm (signing arm)
    final leftArmStart = Offset(
      center.dx - size.width * 0.25,
      center.dy - size.height * 0.1,
    );
    
    final leftArmEnd = Offset(
      center.dx - size.width * 0.4 + (math.sin(gestureAnimation.value * math.pi) * 15),
      center.dy - size.height * 0.2 + (math.cos(gestureAnimation.value * math.pi) * 10),
    );
    
    // Right arm
    final rightArmStart = Offset(
      center.dx + size.width * 0.25,
      center.dy - size.height * 0.1,
    );
    
    final rightArmEnd = Offset(
      center.dx + size.width * 0.4,
      center.dy - size.height * 0.15,
    );
    
    // Draw arms with 3D effect
    for (int i = 0; i < 3; i++) {
      final depth = i * 1.0;
      final scale = 1.0 - (i * 0.1);
      
      final armPaint = Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.blue.shade600.withOpacity(1.0 - (i * 0.2))
        ..strokeWidth = armWidth * scale
        ..strokeCap = StrokeCap.round;
      
      // Left arm
      canvas.drawLine(
        Offset(leftArmStart.dx, leftArmStart.dy + depth),
        Offset(leftArmEnd.dx, leftArmEnd.dy + depth),
        armPaint,
      );
      
      // Right arm
      canvas.drawLine(
        Offset(rightArmStart.dx, rightArmStart.dy + depth),
        Offset(rightArmEnd.dx, rightArmEnd.dy + depth),
        armPaint,
      );
    }
  }

  void _drawSigningHands(Canvas canvas, Size size, Offset center) {
    final handRadius = size.width * 0.06;
    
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
    
    // Draw hands with 3D effect
    for (int i = 0; i < 3; i++) {
      final depth = i * 1.0;
      final scale = 1.0 - (i * 0.1);
      
      final handPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = Colors.blue.shade400.withOpacity(1.0 - (i * 0.2));
      
      final handStrokePaint = Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.blue.shade800.withOpacity(1.0 - (i * 0.2))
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
    final random = math.Random(42); // Fixed seed for consistent positioning
    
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
    final random = math.Random(42); // Fixed seed for consistent positioning
    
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

  void _drawClothingDetails(Canvas canvas, Size size, Offset center) {
    // Draw shirt collar
    final collarPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white.withOpacity(0.8);
    
    final collarRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy - size.height * 0.15),
        width: size.width * 0.3,
        height: size.height * 0.08,
      ),
      const Radius.circular(15),
    );
    
    canvas.drawRRect(collarRect, collarPaint);
    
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

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class DepthPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white.withOpacity(0.1);
    
    // Create depth pattern with dots
    for (int i = 0; i < size.width; i += 25) {
      for (int j = 0; j < size.height; j += 25) {
        if ((i + j) % 50 == 0) {
          canvas.drawCircle(
            Offset(i.toDouble(), j.toDouble()),
            1.5,
            paint,
          );
        }
      }
    }
    
    // Add subtle grid lines for depth
    final gridPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = 0.5;
    
    for (int i = 0; i < size.width; i += 50) {
      canvas.drawLine(
        Offset(i.toDouble(), 0),
        Offset(i.toDouble(), size.height),
        gridPaint,
      );
    }
    
    for (int j = 0; j < size.height; j += 50) {
      canvas.drawLine(
        Offset(0, j.toDouble()),
        Offset(size.width, j.toDouble()),
        gridPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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

class UKFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // UK flag simplified design
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white;
    
    // White background
    canvas.drawRect(Offset.zero & size, paint);
    
    // Red cross
    paint.color = Colors.red.shade700;
    final crossWidth = size.width * 0.15;
    
    // Vertical line
    canvas.drawRect(
      Rect.fromLTWH(
        (size.width - crossWidth) / 2,
        0,
        crossWidth,
        size.height,
      ),
      paint,
    );
    
    // Horizontal line
    canvas.drawRect(
      Rect.fromLTWH(
        0,
        (size.height - crossWidth) / 2,
        size.width,
        crossWidth,
      ),
      paint,
    );
    
    // Blue background for diagonal crosses
    paint.color = Colors.blue.shade800;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
    
    // Red diagonal crosses
    paint.color = Colors.red.shade700;
    final diagonalWidth = crossWidth * 0.8;
    
    // Diagonal lines
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(diagonalWidth, diagonalWidth)
      ..moveTo(size.width, 0)
      ..lineTo(size.width - diagonalWidth, diagonalWidth)
      ..moveTo(0, size.height)
      ..lineTo(diagonalWidth, size.height - diagonalWidth)
      ..moveTo(size.width, size.height)
      ..lineTo(size.width - diagonalWidth, size.height - diagonalWidth);
    
         final pathPaint = Paint()
       ..strokeWidth = crossWidth
       ..style = PaintingStyle.stroke
       ..color = Colors.red.shade700;
     canvas.drawPath(path, pathPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SaudiFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Saudi flag simplified design
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.green.shade600;
    
    // Green background
    canvas.drawRect(Offset.zero & size, paint);
    
    // White text (simplified as rectangle)
    paint.color = Colors.white;
    final textWidth = size.width * 0.6;
    final textHeight = size.height * 0.3;
    
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: textWidth,
        height: textHeight,
      ),
      paint,
    );
    
    // Sword design (simplified)
    paint.color = Colors.white;
    final swordWidth = size.width * 0.4;
    final swordHeight = size.height * 0.15;
    
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: swordWidth,
        height: swordHeight,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
} 