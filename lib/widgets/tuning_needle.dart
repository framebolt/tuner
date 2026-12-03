library tuning_needle;

import 'package:flutter/material.dart';
import 'dart:math' as math;

/// A tuning needle widget showing cents deviation
class TuningNeedle extends StatelessWidget {
  final double cents; // -50 to +50 typically
  final double inTuneRange; // Cents range considered "in tune"
  final double maxDisplayCents; // Maximum cents to display
  final bool showCentsValue;
  final Color inTuneColor;
  final Color flatColor;
  final Color sharpColor;
  final double width;
  final double height;

  const TuningNeedle({
    super.key,
    required this.cents,
    this.inTuneRange = 3.0,
    this.maxDisplayCents = 50.0,
    this.showCentsValue = true,
    this.inTuneColor = Colors.green,
    this.flatColor = Colors.blue,
    this.sharpColor = Colors.red,
    this.width = 300,
    this.height = 120,
  });

  @override
  Widget build(BuildContext context) {
    final clampedCents = cents.clamp(-maxDisplayCents, maxDisplayCents);
    final isInTune = clampedCents.abs() <= inTuneRange;

    // Needle position: -1 (left) to +1 (right)
    final needlePosition = (clampedCents / maxDisplayCents).clamp(-1.0, 1.0);

    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _NeedlePainter(
          needlePosition: needlePosition,
          inTuneRange: inTuneRange / maxDisplayCents,
          isInTune: isInTune,
          inTuneColor: inTuneColor,
          flatColor: flatColor,
          sharpColor: sharpColor,
          showCentsValue: showCentsValue,
          cents: cents,
        ),
        size: Size(width, height),
      ),
    );
  }
}

class _NeedlePainter extends CustomPainter {
  final double needlePosition;
  final double inTuneRange;
  final bool isInTune;
  final Color inTuneColor;
  final Color flatColor;
  final Color sharpColor;
  final bool showCentsValue;
  final double cents;

  _NeedlePainter({
    required this.needlePosition,
    required this.inTuneRange,
    required this.isInTune,
    required this.inTuneColor,
    required this.flatColor,
    required this.sharpColor,
    required this.showCentsValue,
    required this.cents,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height * 0.6;
    final scaleLength = size.width * 0.8;
    final scaleStartX = centerX - scaleLength / 2;
    final scaleEndX = centerX + scaleLength / 2;

    // Draw background arc
    _drawBackgroundArc(canvas, size, centerX, centerY, scaleLength);

    // Draw scale markings
    _drawScaleMarkings(canvas, size, centerX, centerY, scaleStartX, scaleEndX, scaleLength);

    // Draw in-tune zone
    _drawInTuneZone(canvas, size, centerX, centerY, scaleStartX, scaleEndX, scaleLength);

    // Draw needle
    _drawNeedle(canvas, size, centerX, centerY, scaleLength);

    // Draw cents value
    if (showCentsValue) {
      _drawCentsValue(canvas, size, centerX, centerY);
    }

    // Draw labels
    _drawLabels(canvas, size, scaleStartX, scaleEndX, centerY, centerX);
  }

  void _drawBackgroundArc(Canvas canvas, Size size, double centerX, double centerY, double scaleLength) {
    final rect = Rect.fromCircle(
      center: Offset(centerX, centerY),
      radius: scaleLength * 0.6,
    );

    final paint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;

    canvas.drawArc(rect, math.pi, math.pi, true, paint);
  }

  void _drawScaleMarkings(Canvas canvas, Size size, double centerX, double centerY,
      double scaleStartX, double scaleEndX, double scaleLength) {
    final paint = Paint()
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Major markings: -50, -25, 0, +25, +50 cents
    for (int i = -50; i <= 50; i += 25) {
      final x = centerX + (i / 50) * (scaleLength / 2);
      final isCenter = i == 0;
      final height = isCenter ? 25.0 : 15.0;

      paint.color = isCenter ? Colors.white.withValues(alpha: 0.8) : Colors.white.withValues(alpha: 0.4);
      paint.strokeWidth = isCenter ? 2.5 : 1.5;

      canvas.drawLine(
        Offset(x, centerY - height),
        Offset(x, centerY + 5),
        paint,
      );
    }

    // Minor markings every 5 cents
    final minorPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..strokeWidth = 1.0;

    for (int i = -50; i <= 50; i += 5) {
      if (i % 25 == 0) continue;
      final x = centerX + (i / 50) * (scaleLength / 2);
      canvas.drawLine(
        Offset(x, centerY - 8),
        Offset(x, centerY + 2),
        minorPaint,
      );
    }
  }

  void _drawInTuneZone(Canvas canvas, Size size, double centerX, double centerY,
      double scaleStartX, double scaleEndX, double scaleLength) {
    final inTuneWidth = inTuneRange * scaleLength;
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(centerX, centerY),
        width: inTuneWidth,
        height: 30,
      ),
      const Radius.circular(8),
    );

    final paint = Paint()
      ..color = inTuneColor.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;

    canvas.drawRRect(rect, paint);

    // Border
    final borderPaint = Paint()
      ..color = inTuneColor.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawRRect(rect, borderPaint);
  }

  void _drawNeedle(Canvas canvas, Size size, double centerX, double centerY, double scaleLength) {
    final needleX = centerX + needlePosition * (scaleLength / 2);
    final needleTopY = centerY - 35;
    final needleBottomY = centerY + 10;

    // Needle color based on position
    Color needleColor;
    if (isInTune) {
      needleColor = inTuneColor;
    } else if (needlePosition < 0) {
      needleColor = flatColor;
    } else {
      needleColor = sharpColor;
    }

    // Needle shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    final shadowPath = Path()
      ..moveTo(needleX + 2, needleTopY + 2)
      ..lineTo(needleX + 4, centerY + 2)
      ..lineTo(needleX, needleBottomY + 2)
      ..close();

    canvas.drawPath(shadowPath, shadowPaint);

    // Needle body
    final needlePaint = Paint()
      ..color = needleColor
      ..style = PaintingStyle.fill;

    final needlePath = Path()
      ..moveTo(needleX, needleTopY)
      ..lineTo(needleX + 3, centerY)
      ..lineTo(needleX - 3, centerY)
      ..close();

    canvas.drawPath(needlePath, needlePaint);

    // Needle base circle
    final basePaint = Paint()..color = needleColor;
    canvas.drawCircle(Offset(needleX, centerY + 2), 6, basePaint);

    // Center dot on base
    final centerDotPaint = Paint()..color = Colors.white.withValues(alpha: 0.8);
    canvas.drawCircle(Offset(needleX, centerY + 2), 3, centerDotPaint);
  }

  void _drawCentsValue(Canvas canvas, Size size, double centerX, double centerY) {
    final text = cents > 0 ? '+${cents.toStringAsFixed(1)}' : cents.toStringAsFixed(1);
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: isInTune ? inTuneColor : (cents < 0 ? flatColor : sharpColor),
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(centerX - textPainter.width / 2, centerY + 25),
    );

    // "cents" label
    final centsPainter = TextPainter(
      text: TextSpan(
        text: 'cents',
        style: TextStyle(
          fontSize: 12,
          color: Colors.white.withValues(alpha: 0.6),
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    centsPainter.layout();
    centsPainter.paint(
      canvas,
      Offset(centerX - centsPainter.width / 2, centerY + 55),
    );
  }

  void _drawLabels(Canvas canvas, Size size, double scaleStartX, double scaleEndX, double centerY, double centerX) {
    final labelStyle = TextStyle(
      fontSize: 12,
      color: Colors.white.withValues(alpha: 0.6),
    );

    // Flat label (left)
    final flatPainter = TextPainter(
      text: TextSpan(text: '♭ Flat', style: labelStyle),
      textDirection: TextDirection.ltr,
    );
    flatPainter.layout();
    flatPainter.paint(
      canvas,
      Offset(scaleStartX - flatPainter.width / 2, centerY - 50),
    );

    // Sharp label (right)
    final sharpPainter = TextPainter(
      text: TextSpan(text: 'Sharp ♯', style: labelStyle),
      textDirection: TextDirection.ltr,
    );
    sharpPainter.layout();
    sharpPainter.paint(
      canvas,
      Offset(scaleEndX - sharpPainter.width / 2, centerY - 50),
    );

    // In tune label (center)
    if (isInTune) {
      final inTunePainter = TextPainter(
        text: TextSpan(
          text: '✓ In Tune',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: inTuneColor),
        ),
        textDirection: TextDirection.ltr,
      );
      inTunePainter.layout();
      inTunePainter.paint(
        canvas,
        Offset(centerX - inTunePainter.width / 2, centerY - 60),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _NeedlePainter oldDelegate) {
    return oldDelegate.needlePosition != needlePosition ||
        oldDelegate.isInTune != isInTune ||
        oldDelegate.cents != cents;
  }
}