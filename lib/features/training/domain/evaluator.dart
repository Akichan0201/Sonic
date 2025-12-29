import 'package:sonic/features/training/domain/entities.dart';

class SonicEvaluator {
  /// Evaluates a distance exercise response.
  /// userChoice: 'A' or 'B' (representing tone 1 or 2) or 'up'/'down' etc.
  static EvaluationResult evaluateDistance({
    required double refFreq,
    required double toneAFreq,
    required double toneBFreq,
    required String userChoice,
  }) {
    final distA = (toneAFreq - refFreq).abs();
    final distB = (toneBFreq - refFreq).abs();
    
    final bool aFurther = distA > distB;
    final String correctChoice = aFurther ? 'A' : 'B';
    
    if (distA == distB) return EvaluationResult.unclear;
    
    return userChoice.toUpperCase() == correctChoice 
        ? EvaluationResult.correct 
        : EvaluationResult.off;
  }

  static EvaluationResult evaluateDirection({
    required double startFreq,
    required double endFreq,
    required String userChoice, // 'UP' or 'DOWN'
  }) {
    if (startFreq == endFreq) return EvaluationResult.unclear;
    
    final bool isUp = endFreq > startFreq;
    final String correctChoice = isUp ? 'UP' : 'DOWN';
    
    return userChoice.toUpperCase() == correctChoice 
        ? EvaluationResult.correct 
        : EvaluationResult.off;
  }

  static EvaluationResult evaluateTension({
    required bool isStable,
    required String userChoice, // 'STABLE' or 'UNSTABLE'
  }) {
    final String correctChoice = isStable ? 'STABLE' : 'UNSTABLE';
    
    return userChoice.toUpperCase() == correctChoice 
        ? EvaluationResult.correct 
        : EvaluationResult.off;
  }
}
