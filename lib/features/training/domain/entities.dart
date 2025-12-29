enum SkillStatus { emerging, inconsistent, stable }

enum ExerciseType { distance, direction, tension }

enum EvaluationResult { correct, off, unclear }

class ModuleEntity {
  final String id;
  final String title;
  final String goal;
  final List<SkillEntity> skills;

  ModuleEntity({
    required this.id,
    required this.title,
    required this.goal,
    required this.skills,
  });
}

class SkillEntity {
  final String id;
  final String title;
  final SkillStatus status;

  SkillEntity({
    required this.id,
    required this.title,
    this.status = SkillStatus.emerging,
  });
}

abstract class ExerciseEntity {
  final String id;
  final ExerciseType type;

  ExerciseEntity({required this.id, required this.type});
}

class DistanceExercise extends ExerciseEntity {
  final double referenceFrequency;
  final double targetFrequency;

  DistanceExercise({
    required String id,
    required this.referenceFrequency,
    required this.targetFrequency,
  }) : super(id: id, type: ExerciseType.distance);
}

class DirectionExercise extends ExerciseEntity {
  final double referenceFrequency;
  final double targetFrequency;

  DirectionExercise({
    required String id,
    required this.referenceFrequency,
    required this.targetFrequency,
  }) : super(id: id, type: ExerciseType.direction);
}

class TensionExercise extends ExerciseEntity {
  final double frequency;
  final bool isStable;

  TensionExercise({
    required String id,
    required this.frequency,
    required this.isStable,
  }) : super(id: id, type: ExerciseType.tension);
}

class SessionResult {
  final String id;
  final String moduleId;
  final DateTime startTime;
  final int score;
  final List<ExerciseResponse> responses;

  SessionResult({
    required this.id,
    required this.moduleId,
    required this.startTime,
    required this.score,
    this.responses = const [],
  });
}

class ExerciseResponse {
  final String exerciseId;
  final EvaluationResult result;
  final DateTime timestamp;

  ExerciseResponse({
    required this.exerciseId,
    required this.result,
    required this.timestamp,
  });
}
