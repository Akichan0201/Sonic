import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sonic/features/fretboard/domain/note_event.dart';

class PracticeState {
  final List<FeedbackEvent> feedbacks;
  
  PracticeState({this.feedbacks = const []});

  PracticeState copyWith({List<FeedbackEvent>? feedbacks}) {
    return PracticeState(feedbacks: feedbacks ?? this.feedbacks);
  }
}

class PracticeNotifier extends StateNotifier<PracticeState> {
  PracticeNotifier() : super(PracticeState());

  void addFeedback(FeedbackEvent event) {
    state = state.copyWith(feedbacks: [...state.feedbacks, event]);
    
    // Cleanup old feedbacks after 1s
    Future.delayed(const Duration(seconds: 1), () {
      state = state.copyWith(
        feedbacks: state.feedbacks.where((f) => f != event).toList(),
      );
    });
  }

  void evaluateTap(double currentTime, int stringIndex, List<NoteEvent> activeNotes) {
    // Simple evaluation logic for UI demonstration
    final matchingNote = activeNotes.where((n) => n.stringIndex == stringIndex).firstWhere(
      (n) => (n.startTime - currentTime).abs() < 0.3,
      orElse: () => NoteEvent(id: '-1', stringIndex: -1, fretIndex: -1, startTime: -1),
    );

    if (matchingNote.id != '-1') {
      final diff = (matchingNote.startTime - currentTime).abs();
      FeedbackType type = FeedbackType.hit;
      if (diff > 0.15) {
        type = currentTime < matchingNote.startTime ? FeedbackType.early : FeedbackType.late;
      }
      addFeedback(FeedbackEvent(type: type, stringIndex: stringIndex, timestamp: currentTime));
    } else {
      addFeedback(FeedbackEvent(type: FeedbackType.miss, stringIndex: stringIndex, timestamp: currentTime));
    }
  }
}

final practiceProvider = StateNotifierProvider<PracticeNotifier, PracticeState>((ref) {
  return PracticeNotifier();
});
