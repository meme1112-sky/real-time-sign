import 'package:flutter/material.dart';
import 'dart:math' as math;

class DemoAvatarWidget extends StatefulWidget {
  final String? signText;
  final String language;
  final bool isAnimating;

  const DemoAvatarWidget({
    super.key,
    this.signText,
    required this.language,
    this.isAnimating = false,
  });

  @override
  State<DemoAvatarWidget> createState() => _DemoAvatarWidgetState();
}

class _DemoAvatarWidgetState extends State<DemoAvatarWidget>
    with TickerProviderStateMixin {
  late AnimationController _headController;
  late AnimationController _handController;
  late AnimationController _bodyController;
  late Animation<double> _headAnimation;
  late Animation<double> _handAnimation;
  late Animation<double> _bodyAnimation;

  @override
  void initState() {
    super.initState();
    
    // Initialize animation controllers
    _headController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _handController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _bodyController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    // Create animations
    _headAnimation = Tween<double>(
      begin: 0.0,
      end: 2 * math.pi,
    ).animate(CurvedAnimation(
      parent: _headController,
      curve: Curves.easeInOut,
    ));

    _handAnimation = Tween<double>(
      begin: -0.3,
      end: 0.3,
    ).animate(CurvedAnimation(
      parent: _handController,
      curve: Curves.elasticOut,
    ));

    _bodyAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _bodyController,
      curve: Curves.easeInOut,
    ));

    // Start animations if needed
    if (widget.isAnimating) {
      _startAnimations();
    }
  }

  @override
  void didUpdateWidget(DemoAvatarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isAnimating != oldWidget.isAnimating) {
      if (widget.isAnimating) {
        _startAnimations();
      } else {
        _stopAnimations();
      }
    }
  }

  void _startAnimations() {
    _headController.repeat();
    _handController.repeat(reverse: true);
    _bodyController.repeat(reverse: true);
  }

  void _stopAnimations() {
    _headController.stop();
    _handController.stop();
    _bodyController.stop();
  }

  @override
  void dispose() {
    _headController.dispose();
    _handController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: 400,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.blue.shade100,
            Colors.blue.shade50,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header with language indicator
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.language == 'en' ? 'Sign Language Avatar' : 'أفاتار لغة الإشارة',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade800,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: widget.language == 'en' ? Colors.blue : Colors.green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    widget.language == 'en' ? 'EN' : 'عربي',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Avatar body
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Background pattern
                Positioned.fill(
                  child: CustomPaint(
                    painter: BackgroundPatternPainter(),
                  ),
                ),
                
                // Avatar figure
                AnimatedBuilder(
                  animation: _bodyAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: 0.8 + (_bodyAnimation.value * 0.2),
                      child: _buildAvatarFigure(),
                    );
                  },
                ),
                
                // Sign text overlay
                if (widget.signText != null)
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 5,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        widget.signText!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.blue.shade800,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarFigure() {
    return CustomPaint(
      size: const Size(200, 300),
      painter: AvatarPainter(
        headAnimation: _headAnimation,
        handAnimation: _handAnimation,
        language: widget.language,
      ),
    );
  }
}

class AvatarPainter extends CustomPainter {
  final Animation<double> headAnimation;
  final Animation<double> handAnimation;
  final String language;

  AvatarPainter({
    required this.headAnimation,
    required this.handAnimation,
    required this.language,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.blue.shade600;

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.blue.shade800
      ..strokeWidth = 2;

    // Draw body
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.6),
        width: 80,
        height: 120,
      ),
      const Radius.circular(40),
    );
    canvas.drawRRect(bodyRect, paint);
    canvas.drawRRect(bodyRect, strokePaint);

    // Draw head with animation
    final headCenter = Offset(
      size.width / 2 + (math.sin(headAnimation.value) * 5),
      size.height * 0.25,
    );
    canvas.drawCircle(headCenter, 35, paint);
    canvas.drawCircle(headCenter, 35, strokePaint);

    // Draw eyes
    final eyePaint = Paint()..color = Colors.white;
    final pupilPaint = Paint()..color = Colors.black;
    
    // Left eye
    canvas.drawCircle(
      Offset(headCenter.dx - 15, headCenter.dy - 5),
      8,
      eyePaint,
    );
    canvas.drawCircle(
      Offset(headCenter.dx - 15, headCenter.dy - 5),
      4,
      pupilPaint,
    );
    
    // Right eye
    canvas.drawCircle(
      Offset(headCenter.dx + 15, headCenter.dy - 5),
      8,
      eyePaint,
    );
    canvas.drawCircle(
      Offset(headCenter.dx + 15, headCenter.dy - 5),
      4,
      pupilPaint,
    );

    // Draw mouth
    final mouthPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.black
      ..strokeWidth = 2;
    
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(headCenter.dx, headCenter.dy + 10),
        width: 20,
        height: 15,
      ),
      0,
      math.pi,
      false,
      mouthPaint,
    );

    // Draw arms with animation
    final leftArmPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.blue.shade600
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    final rightArmPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.blue.shade600
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    // Left arm (signing hand)
    final leftArmStart = Offset(size.width / 2 - 40, size.height * 0.5);
    final leftArmEnd = Offset(
      size.width / 2 - 60 + (handAnimation.value * 20),
      size.height * 0.3 + (handAnimation.value * 10),
    );
    canvas.drawLine(leftArmStart, leftArmEnd, leftArmPaint);

    // Right arm
    final rightArmStart = Offset(size.width / 2 + 40, size.height * 0.5);
    final rightArmEnd = Offset(
      size.width / 2 + 60,
      size.height * 0.4,
    );
    canvas.drawLine(rightArmStart, rightArmEnd, rightArmPaint);

    // Draw hands
    final handPaint = Paint()..color = Colors.blue.shade400;
    final handStrokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.blue.shade800
      ..strokeWidth = 2;

    // Left hand (signing)
    canvas.drawCircle(leftArmEnd, 12, handPaint);
    canvas.drawCircle(leftArmEnd, 12, handStrokePaint);

    // Right hand
    canvas.drawCircle(rightArmEnd, 12, handPaint);
    canvas.drawCircle(rightArmEnd, 12, handStrokePaint);

    // Add some sign language symbols
    _drawSignSymbols(canvas, size, leftArmEnd);
  }

  void _drawSignSymbols(Canvas canvas, Size size, Offset handPosition) {
    final symbolPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.orange.shade600
      ..strokeWidth = 3;

    // Draw sign language symbols around the hand
    if (language == 'en') {
      // English signs - draw some basic symbols
      _drawSignSymbol(canvas, handPosition, symbolPaint, 'A');
      _drawSignSymbol(canvas, handPosition, symbolPaint, 'B');
      _drawSignSymbol(canvas, handPosition, symbolPaint, 'C');
    } else {
      // Arabic signs - draw different symbols
      _drawSignSymbol(canvas, handPosition, symbolPaint, 'أ');
      _drawSignSymbol(canvas, handPosition, symbolPaint, 'ب');
      _drawSignSymbol(canvas, handPosition, symbolPaint, 'ت');
    }
  }

  void _drawSignSymbol(Canvas canvas, Offset position, Paint paint, String symbol) {
    // Simple symbol representation
    final random = math.Random();
    final offset = Offset(
      (random.nextDouble() - 0.5) * 40,
      (random.nextDouble() - 0.5) * 40,
    );
    
    canvas.drawCircle(
      position + offset,
      8,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class BackgroundPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.blue.shade50;

    // Draw subtle background pattern
    for (int i = 0; i < size.width; i += 30) {
      for (int j = 0; j < size.height; j += 30) {
        if ((i + j) % 60 == 0) {
          canvas.drawCircle(
            Offset(i.toDouble(), j.toDouble()),
            2,
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
} 