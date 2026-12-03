library flute_fingering;

import 'package:flutter/material.dart';
import 'package:tuner_app/l10n/app_localizations.dart';
import '../../data/flute_notes.dart';

/// Visual flute fingering chart
class FluteFingeringChart extends StatelessWidget {
  final FluteNote? currentNote;
  final FluteNote? targetNote;
  final double holeSize;
  final double spacing;

  const FluteFingeringChart({
    super.key,
    this.currentNote,
    this.targetNote,
    this.holeSize = 24,
    this.spacing = 8,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    // Show target note fingering if available, otherwise current
    final displayNote = targetNote ?? currentNote;

    return Column(
      children: [
        if (displayNote != null) ...[
          Text(
            '${displayNote.swara} (${displayNote.westernName})',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          Text(
            '${displayNote.note.frequency.toStringAsFixed(1)} Hz',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Flute visualization
        _FluteVisualization(
          note: displayNote,
          holeSize: holeSize,
          spacing: spacing,
        ),

        const SizedBox(height: 16),

        // All fingerings reference
        _AllFingeringsReference(
          holeSize: holeSize * 0.6,
          spacing: spacing * 0.5,
        ),
      ],
    );
  }
}

class _FluteVisualization extends StatelessWidget {
  final FluteNote? note;
  final double holeSize;
  final double spacing;

  const _FluteVisualization({
    required this.note,
    required this.holeSize,
    required this.spacing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (note == null) {
      return Text(
        'Play a note to see fingering',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
        ),
      );
    }

    // Determine hole states (true = closed, false = open)
    // For bansuri: holes counted from blowing end (top)
    // holesClosed = number of holes closed from top
    final List<bool> holeStates = List.generate(6, (index) {
      // Index 0 = top hole (closest to blowing end)
      // Index 5 = bottom hole
      if (note!.holesClosed == -1) {
        // Shuddha Ma: half-close top hole
        return index == 0 ? false : true; // Special handling in painter
      }
      return index < note!.holesClosed;
    });

    return CustomPaint(
      painter: _FlutePainter(
        holeStates: holeStates,
        isShuddhaMa: note!.holesClosed == -1,
        holeSize: holeSize,
        spacing: spacing,
        blowHolePosition: -1, // Above first hole
      ),
      size: Size(holeSize * 6 + spacing * 5 + 40, holeSize * 3),
    );
  }
}

class _FlutePainter extends CustomPainter {
  final List<bool> holeStates;
  final bool isShuddhaMa;
  final double holeSize;
  final double spacing;
  final int blowHolePosition;

  _FlutePainter({
    required this.holeStates,
    required this.isShuddhaMa,
    required this.holeSize,
    required this.spacing,
    required this.blowHolePosition,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    final startX = 20.0;
    final tubeRadius = holeSize * 1.2;

    // Flute tube body
    final tubePaint = Paint()
      ..color = Colors.brown[700]!
      ..style = PaintingStyle.fill;

    final tubeRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(startX, centerY - tubeRadius, size.width - 40, tubeRadius * 2),
      Radius.circular(tubeRadius),
    );
    canvas.drawRRect(tubeRect, tubePaint);

    // Tube highlight
    final highlightPaint = Paint()
      ..color = Colors.brown[400]!.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(tubeRect, highlightPaint);

    // Blowing hole (embouchure)
    final blowX = startX - 10;
    final blowPaint = Paint()..color = Colors.black.withValues(alpha: 0.5);
    canvas.drawCircle(Offset(blowX, centerY), holeSize * 0.7, blowPaint);

    // Blow arrow
    final arrowPaint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill
      ..strokeWidth = 2;
    final arrowPath = Path()
      ..moveTo(blowX - holeSize, centerY - holeSize * 0.5)
      ..lineTo(blowX - holeSize * 0.5, centerY)
      ..lineTo(blowX - holeSize, centerY + holeSize * 0.5)
      ..close();
    canvas.drawPath(arrowPath, arrowPaint);

    // Finger holes
    for (int i = 0; i < 6; i++) {
      final x = startX + tubeRadius + i * (holeSize + spacing);
      final isClosed = holeStates[i];
      final isHalf = isShuddhaMa && i == 0;

      // Hole shadow
      final shadowPaint = Paint()..color = Colors.black.withValues(alpha: 0.3);
      canvas.drawCircle(
        Offset(x + 2, centerY + 2),
        holeSize / 2,
        shadowPaint,
      );

      // Hole
      final holePaint = Paint()
        ..style = isClosed ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = isClosed ? 0 : 3;

      if (isClosed) {
        holePaint.color = Colors.brown[900]!;
      } else if (isHalf) {
        holePaint.color = Colors.orange;
        // Draw half-hole indicator
        canvas.drawCircle(Offset(x, centerY), holeSize / 2, holePaint);
        // Half-fill indicator
        final halfPaint = Paint()
          ..color = Colors.brown[900]!
          ..style = PaintingStyle.fill;
        final halfRect = Rect.fromLTWH(x - holeSize / 2, centerY, holeSize, holeSize / 2);
        canvas.drawRect(halfRect, halfPaint);
        continue;
      } else {
        holePaint.color = Colors.brown[300]!;
      }

      canvas.drawCircle(Offset(x, centerY), holeSize / 2, holePaint);

      // Hole number label
      final textPainter = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: TextStyle(
            fontSize: holeSize * 0.35,
            color: isClosed ? Colors.white : Colors.brown[900],
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x - textPainter.width / 2, centerY - textPainter.height / 2));
    }

    // Finger labels (left hand top 3, right hand bottom 3)
    final leftHandY = centerY - tubeRadius - 30;
    final rightHandY = centerY + tubeRadius + 10;

    final labelStyle = TextStyle(
      fontSize: 10,
      color: Colors.white.withValues(alpha: 0.7),
    );

    // Left hand (holes 1-3)
    final leftPainter = TextPainter(
      text: TextSpan(text: 'Left Hand', style: labelStyle),
      textDirection: TextDirection.ltr,
    );
    leftPainter.layout();
    leftPainter.paint(canvas, Offset(startX + tubeRadius, leftHandY));

    // Right hand (holes 4-6)
    final rightPainter = TextPainter(
      text: TextSpan(text: 'Right Hand', style: labelStyle),
      textDirection: TextDirection.ltr,
    );
    rightPainter.layout();
    rightPainter.paint(canvas, Offset(startX + tubeRadius + 3 * (holeSize + spacing), rightHandY));
  }

  @override
  bool shouldRepaint(covariant _FlutePainter oldDelegate) {
    return oldDelegate.holeStates != holeStates ||
        oldDelegate.isShuddhaMa != isShuddhaMa;
  }
}

class _AllFingeringsReference extends StatelessWidget {
  final double holeSize;
  final double spacing;

  const _AllFingeringsReference({
    required this.holeSize,
    required this.spacing,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.holesClosed,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: BansuriNotes.notes.map((note) {
            return _MiniFingering(
              note: note,
              holeSize: holeSize,
              spacing: spacing,
            );
          }).toList(),
        ),
        // Shuddha Ma
        _MiniFingering(
          note: BansuriNotes.shuddhaMa,
          holeSize: holeSize,
          spacing: spacing,
        ),
      ],
    );
  }
}

class _MiniFingering extends StatelessWidget {
  final FluteNote note;
  final double holeSize;
  final double spacing;

  const _MiniFingering({
    required this.note,
    required this.holeSize,
    required this.spacing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Tooltip(
      message: '${note.swara} (${note.westernName}) - ${note.note.frequency.toStringAsFixed(1)} Hz',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(
            painter: _MiniFlutePainter(
              holesClosed: note.holesClosed,
              isShuddhaMa: note.holesClosed == -1,
              holeSize: holeSize,
              spacing: spacing,
            ),
            size: Size(holeSize * 6 + spacing * 5, holeSize * 1.5),
          ),
          const SizedBox(height: 2),
          Text(
            note.holesClosed == -1 ? '½' : '${note.holesClosed}',
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          Text(
            note.swara,
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 9,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniFlutePainter extends CustomPainter {
  final int holesClosed;
  final bool isShuddhaMa;
  final double holeSize;
  final double spacing;

  _MiniFlutePainter({
    required this.holesClosed,
    required this.isShuddhaMa,
    required this.holeSize,
    required this.spacing,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;

    for (int i = 0; i < 6; i++) {
      final x = i * (holeSize + spacing) + holeSize / 2;
      bool isClosed;

      if (isShuddhaMa) {
        isClosed = i > 0; // All closed except top (half)
      } else {
        isClosed = i < holesClosed;
      }

      final isHalf = isShuddhaMa && i == 0;

      final paint = Paint()
        ..style = isClosed ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = isClosed ? 0 : 2;

      if (isClosed) {
        paint.color = Colors.brown[900]!;
      } else if (isHalf) {
        paint.color = Colors.orange;
        canvas.drawCircle(Offset(x, centerY), holeSize / 2, paint);
        // Half indicator
        final halfPaint = Paint()
          ..color = Colors.brown[900]!
          ..style = PaintingStyle.fill;
        canvas.drawRect(Rect.fromLTWH(x - holeSize / 2, centerY, holeSize, holeSize / 2), halfPaint);
        continue;
      } else {
        paint.color = Colors.brown[300]!;
      }

      canvas.drawCircle(Offset(x, centerY), holeSize / 2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MiniFlutePainter oldDelegate) {
    return oldDelegate.holesClosed != holesClosed ||
        oldDelegate.isShuddhaMa != isShuddhaMa;
  }
}