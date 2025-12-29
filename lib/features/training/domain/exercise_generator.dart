import 'dart:math';
import 'package:sonic/features/training/domain/entities.dart';

class DynamicExerciseGenerator {
  static final Random _random = Random();

  /// Generates a DistanceExercise based on current mastery level.
  static DistanceExercise generateDistance(SkillStatus mastery) {
    // Basic frequency range (centered around A4)
    final double refFreq = 440.0 + (_random.nextDouble() * 200.0 - 100.0);
    
    // Difficulty scaling: smaller difference as mastery increases
    double diffSemitones;
    switch (mastery) {
      case SkillStatus.stable:
        diffSemitones = 0.5 + _random.nextDouble() * 0.5; // 0.5 to 1.0 semitones
        break;
      case SkillStatus.inconsistent:
        diffSemitones = 1.0 + _random.nextDouble() * 2.0; // 1.0 to 3.0 semitones
        break;
      case SkillStatus.emerging:
      default:
        diffSemitones = 3.0 + _random.nextDouble() * 5.0; // 3.0 to 8.0 semitones
        break;
    }

    final bool higher = _random.nextBool();
    final double ratio = pow(2, diffSemitones / 12.0).toDouble();
    final double targetFreq = higher ? refFreq * ratio : refFreq / ratio;

    return DistanceExercise(
      id: 'ex_dist_${DateTime.now().millisecondsSinceEpoch}',
      referenceFrequency: refFreq,
      targetFrequency: targetFreq,
    );
  }

  /// Generates a DirectionExercise.
  static DirectionExercise generateDirection(SkillStatus mastery) {
    final double startFreq = 300.0 + _random.nextDouble() * 400.0;
    
    double diffSemitones = mastery == SkillStatus.stable ? 0.5 : (mastery == SkillStatus.inconsistent ? 1.5 : 3.0);
    
    final bool isUp = _random.nextBool();
    final double ratio = pow(2, diffSemitones / 12.0).toDouble();
    final double endFreq = isUp ? startFreq * ratio : startFreq / ratio;

    return DirectionExercise(
      id: 'ex_dir_${DateTime.now().millisecondsSinceEpoch}',
      referenceFrequency: startFreq,
      targetFrequency: endFreq,
    );
  }

  /// Generates a TensionExercise.
  static TensionExercise generateTension(SkillStatus mastery) {
    // In Module 2, stabilization is key. 
    // Stable: Pure frequency. Unstable: Detuned or with "tension"
    final double freq = 440.0 + (_random.nextDouble() * 100.0 - 50.0);
    final bool isStable = _random.nextBool();

    return TensionExercise(
      id: 'ex_ten_${DateTime.now().millisecondsSinceEpoch}',
      frequency: freq,
      isStable: isStable,
    );
  }
}
