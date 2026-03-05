import 'dart:math';

import 'package:flutter/material.dart';

import '../models/option_model.dart';

/// Custom painter that draws the fortune wheel.
///
/// Every segment is **equal in angular size** (`2π / N`), regardless
/// of the option's weight, so the player cannot visually distinguish
/// high-probability options from low-probability ones.
class WheelPainter extends CustomPainter {
  final List<WheelOption> options;

  WheelPainter({required this.options});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2;

    final segmentAngle = 2 * pi / options.length;

    // Draw each segment.
    for (int i = 0; i < options.length; i++) {
      final startAngle = i * segmentAngle - pi / 2; // start from top

      // --- Segment arc ---
      final paint = Paint()
        ..color = options[i].color
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        segmentAngle,
        true,
        paint,
      );

      // --- Segment border ---
      final borderPaint = Paint()
        ..color = Colors.white.withAlpha(80)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        segmentAngle,
        true,
        borderPaint,
      );

      // --- Label ---
      _drawLabel(canvas, center, radius, startAngle, segmentAngle, options[i]);
    }

    // --- Outer ring ---
    final outerRingPaint = Paint()
      ..color = Colors.white.withAlpha(40)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    canvas.drawCircle(center, radius, outerRingPaint);

    // --- Center hub ---
    final hubGradient = Paint()
      ..shader = RadialGradient(
        colors: [Colors.white, Colors.grey.shade300],
      ).createShader(Rect.fromCircle(center: center, radius: 22));
    canvas.drawCircle(center, 22, hubGradient);

    final hubBorder = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, 22, hubBorder);
  }

  /// Draws the option label centered within its arc segment.
  void _drawLabel(
    Canvas canvas,
    Offset center,
    double radius,
    double startAngle,
    double sweepAngle,
    WheelOption option,
  ) {
    final midAngle = startAngle + sweepAngle / 2;
    // Position the text at ~60 % of the radius from center.
    final textRadius = radius * 0.6;
    final textCenter = Offset(
      center.dx + textRadius * cos(midAngle),
      center.dy + textRadius * sin(midAngle),
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: option.title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: radius * 0.5);

    // Rotate the text so it aligns with the segment direction.
    canvas.save();
    canvas.translate(textCenter.dx, textCenter.dy);
    canvas.rotate(midAngle + pi / 2);
    textPainter.paint(
      canvas,
      Offset(-textPainter.width / 2, -textPainter.height / 2),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant WheelPainter oldDelegate) => false;
}
