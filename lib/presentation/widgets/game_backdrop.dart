import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme.dart';

class GameBackdrop extends StatefulWidget {
  const GameBackdrop({super.key, required this.child, this.safeArea = true});

  final Widget child;
  final bool safeArea;

  @override
  State<GameBackdrop> createState() => _GameBackdropState();
}

class _GameBackdropState extends State<GameBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..repeat();

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = widget.safeArea
        ? SafeArea(bottom: false, child: widget.child)
        : widget.child;
    return ColoredBox(
      color: GameTheme.voidColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.35),
                radius: 1.15,
                colors: [Color(0xFF3B1E61), GameTheme.background, GameTheme.voidColor],
                stops: [0, 0.48, 1],
              ),
            ),
          ),
          CustomPaint(painter: _AtmospherePainter(_motion)),
          content,
        ],
      ),
    );
  }
}

class _AtmospherePainter extends CustomPainter {
  _AtmospherePainter(this.motion) : super(repaint: motion);

  final Animation<double> motion;

  @override
  void paint(Canvas canvas, Size size) {
    final t = motion.value * math.pi * 2;
    final starPaint = Paint()..color = Colors.white;
    for (var i = 0; i < 30; i++) {
      final x = ((i * 83.0 + math.sin(t + i) * 8) % size.width);
      final baseY = (i * 137.0) % size.height;
      final y = (baseY + motion.value * 24) % size.height;
      final pulse = 0.08 + (math.sin(t * 1.7 + i) + 1) * 0.08;
      starPaint.color = Colors.white.withValues(alpha: pulse);
      canvas.drawCircle(Offset(x, y), i % 7 == 0 ? 1.4 : 0.7, starPaint);
    }

    final ringPaint = Paint()
      ..color = GameTheme.accent.withValues(alpha: 0.035)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final center = Offset(size.width / 2, size.height * 0.43);
    canvas.drawCircle(center, size.width * 0.52, ringPaint);
    canvas.drawCircle(center, size.width * 0.38, ringPaint);

    final boltPaint = Paint()
      ..color = GameTheme.accent.withValues(alpha: 0.045)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final bolt = Path()
      ..moveTo(size.width * 0.08, size.height * 0.18)
      ..lineTo(size.width * 0.19, size.height * 0.26)
      ..lineTo(size.width * 0.14, size.height * 0.31)
      ..lineTo(size.width * 0.27, size.height * 0.41);
    canvas.drawPath(bolt, boltPaint);
  }

  @override
  bool shouldRepaint(covariant _AtmospherePainter oldDelegate) => false;
}
