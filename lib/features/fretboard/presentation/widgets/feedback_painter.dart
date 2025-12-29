import 'package:flutter/material.dart';
import 'package:sonic/core/theme/sonic_ui_system.dart';
import 'package:sonic/features/fretboard/domain/note_event.dart';

class FeedbackPainter extends CustomPainter {
  final List<FeedbackEvent> feedbacks;
  final double currentTime;

  FeedbackPainter({
    required this.feedbacks,
    required this.currentTime,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double stringHeight = size.height / 7;
    
    for (var feedback in feedbacks) {
      final age = currentTime - feedback.timestamp;
      if (age < 0.5) { // Show for 500ms
        _drawFeedbackEffect(canvas, size, stringHeight, feedback, age);
      }
    }
  }

  void _drawFeedbackEffect(Canvas canvas, Size size, double stringHeight, FeedbackEvent feedback, double age) {
    final double y = feedback.stringIndex * stringHeight;
    final double x = 100.0; // Play line position
    
    final double progress = age / 0.5;
    final double opacity = 1.0 - progress;
    
    Color color;
    switch (feedback.type) {
      case FeedbackType.hit:
        color = SonicUI.success;
        break;
      case FeedbackType.miss:
        color = SonicUI.destructive;
        break;
      case FeedbackType.early:
      case FeedbackType.late:
        color = SonicUI.warning;
        break;
    }

    // Solid Expanding Ring
    final paint = Paint()
      ..color = color.withOpacity(opacity * 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    
    canvas.drawCircle(Offset(x, y), 10 + (40 * progress), paint);
    
    // Center Solid Burst
    final corePaint = Paint()..color = color.withOpacity(opacity);
    canvas.drawCircle(Offset(x, y), 8 * (1.0 - progress), corePaint);
  }

  @override
  bool shouldRepaint(covariant FeedbackPainter oldDelegate) {
    return oldDelegate.currentTime != currentTime || oldDelegate.feedbacks != feedbacks;
  }
}
