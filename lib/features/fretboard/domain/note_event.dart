import 'package:flutter/material.dart';

enum FeedbackType { hit, miss, early, late }

class NoteEvent {
  final String id;
  final int stringIndex; // 1-6
  final int fretIndex;
  final double startTime; // seconds
  final double duration;  // seconds

  NoteEvent({
    required this.id,
    required this.stringIndex,
    required this.fretIndex,
    required this.startTime,
    this.duration = 0.5,
  });
}

class FeedbackEvent {
  final FeedbackType type;
  final int stringIndex;
  final double timestamp;

  FeedbackEvent({
    required this.type,
    required this.stringIndex,
    required this.timestamp,
  });
}
