import 'package:flutter/material.dart';
import 'package:sonic/core/theme/sonic_ui_system.dart';
import 'package:sonic/features/fretboard/domain/fret_cell.dart';

class FretboardPainter extends CustomPainter {
  final Map<int, List<FretCell>> fretboard;
  final Set<int> highlightedNoteIndices;
  final int rootNoteIndex;
  final FretCell? tappedCell;

  FretboardPainter({
    required this.fretboard,
    required this.highlightedNoteIndices,
    required this.rootNoteIndex,
    this.tappedCell,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double fretWidth = size.width / 16;
    final double stringHeight = size.height / 7;
    
    _drawFretboardBase(canvas, size);
    _drawFrets(canvas, size, fretWidth);
    _drawStrings(canvas, size, stringHeight);
    _drawNotes(canvas, size, fretWidth, stringHeight);
    _drawTappedFeedback(canvas, fretWidth, stringHeight);
  }

  void _drawFretboardBase(Canvas canvas, Size size) {
    final paint = Paint()..color = SonicUI.bgFretWood;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  void _drawFrets(Canvas canvas, Size size, double fretWidth) {
    final paint = Paint()
      ..color = SonicUI.borderFretLine
      ..strokeWidth = 2.0;

    for (int i = 0; i <= 15; i++) {
      final double x = i * fretWidth;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  void _drawStrings(Canvas canvas, Size size, double stringHeight) {
    for (int i = 1; i <= 6; i++) {
      final double y = i * stringHeight;
      final paint = Paint()
        ..color = SonicUI.bgString.withOpacity(0.5)
        ..strokeWidth = 1.0 + (6 - i) * 0.5; // Thicker low strings
      
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawNotes(Canvas canvas, Size size, double fretWidth, double stringHeight) {
    for (var entry in fretboard.entries) {
      final int stringNum = entry.key;
      final List<FretCell> cells = entry.value;
      
      for (var cell in cells) {
        final isHighlighted = highlightedNoteIndices.contains(cell.noteIndex);
        final isRoot = cell.noteIndex == rootNoteIndex;

        if (isHighlighted || isRoot) {
          _drawSolidNote(canvas, cell, fretWidth, stringHeight, isRoot);
        }
      }
    }
  }

  void _drawSolidNote(Canvas canvas, FretCell cell, double fretWidth, double stringHeight, bool isRoot) {
    final double x = (cell.fret * fretWidth) + (fretWidth / 2);
    final double y = (cell.string * stringHeight);
    
    // Background circle (Solid Cyan / bgNoteActive)
    final paint = Paint()
      ..color = SonicUI.bgNoteActive
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(Offset(x, y), 14, paint);

    if (isRoot) {
      final borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(Offset(x, y), 14, borderPaint);
    }

    // Text (font-mono: Space Mono)
    final textPainter = TextPainter(
      text: TextSpan(
        text: cell.note,
        style: SonicUI.mono.copyWith(
          color: Colors.black, 
          fontSize: 10, 
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    
    textPainter.paint(canvas, Offset(x - textPainter.width/2, y - textPainter.height/2));
  }

  void _drawTappedFeedback(Canvas canvas, double fretWidth, double stringHeight) {
    if (tappedCell == null) return;
    
    final double x = (tappedCell!.fret * fretWidth) + (fretWidth / 2);
    final double y = (tappedCell!.string * stringHeight);
    
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(Offset(x, y), 20, paint);
  }

  @override
  bool shouldRepaint(covariant FretboardPainter oldDelegate) {
    return oldDelegate.highlightedNoteIndices != highlightedNoteIndices ||
           oldDelegate.rootNoteIndex != rootNoteIndex ||
           oldDelegate.tappedCell != tappedCell;
  }
}
