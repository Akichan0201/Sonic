import 'package:flutter/material.dart';
import 'package:sonic/core/theme/sonic_ui_system.dart';
import 'package:sonic/features/fretboard/domain/note_event.dart';

class NotePainter extends CustomPainter {
  final List<NoteEvent> notes;
  final double currentTime;
  final double pixelsPerSecond;
  final double playLineX;

  NotePainter({
    required this.notes,
    required this.currentTime,
    this.pixelsPerSecond = 200.0,
    this.playLineX = 100.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double stringHeight = size.height / 7;
    
    _drawPlayLine(canvas, size);
    _drawNotes(canvas, size, stringHeight);
  }

  void _drawPlayLine(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = SonicUI.primary
      ..strokeWidth = 3.0;
    
    // Abstract solid play line
    canvas.drawLine(Offset(playLineX, 0), Offset(playLineX, size.height), paint);
    
    // Play line subtle indicator
    final markerPaint = Paint()
      ..color = SonicUI.primary.withOpacity(0.2);
    canvas.drawRect(Rect.fromLTWH(playLineX - 20, 0, 20, size.height), markerPaint);
  }

  void _drawNotes(Canvas canvas, Size size, double stringHeight) {
    for (var note in notes) {
      final double x = playLineX + (note.startTime - currentTime) * pixelsPerSecond;
      final double y = note.stringIndex * stringHeight;

      if (x > -100 && x < size.width + 100) {
        _drawSolidNotePill(canvas, Offset(x, y), note);
      }
    }
  }

  void _drawSolidNotePill(Canvas canvas, Offset center, NoteEvent note) {
    final paintCore = Paint()..color = SonicUI.bgNoteActive;

    // Solid circle
    canvas.drawCircle(center, 14, paintCore);
    
    // White border for clarity
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, 14, borderPaint);
    
    // Bold text (font-mono: Space Mono)
    final textPainter = TextPainter(
      text: TextSpan(
        text: note.fretIndex.toString(),
        style: SonicUI.mono.copyWith(
          color: Colors.black, 
          fontSize: 10, 
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    
    textPainter.paint(canvas, Offset(center.dx - textPainter.width/2, center.dy - textPainter.height/2));
  }

  @override
  bool shouldRepaint(covariant NotePainter oldDelegate) {
    return oldDelegate.currentTime != currentTime || oldDelegate.notes != notes;
  }
}
