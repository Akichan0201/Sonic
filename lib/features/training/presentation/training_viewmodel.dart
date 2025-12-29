import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sonic/core/audio/sonic_audio_service.dart';
import 'package:sonic/features/training/domain/entities.dart';
import 'package:sonic/features/training/domain/evaluator.dart';
import 'package:sonic/features/training/domain/exercise_generator.dart';
import 'package:sonic/features/training/data/training_repository.dart';
import 'package:sonic/shared/providers.dart';

enum TrainingStatus { idle, playing, waitingForInput, feedback }

class TrainingState {
  final TrainingStatus status;
  final ExerciseEntity? currentExercise;
  final EvaluationResult? lastResult;
  final int score;

  TrainingState({
    this.status = TrainingStatus.idle,
    this.currentExercise,
    this.lastResult,
    this.score = 0,
  });

  TrainingState copyWith({
    TrainingStatus? status,
    ExerciseEntity? currentExercise,
    EvaluationResult? lastResult,
    int? score,
  }) {
    return TrainingState(
      status: status ?? this.status,
      currentExercise: currentExercise ?? this.currentExercise,
      lastResult: lastResult ?? this.lastResult,
      score: score ?? this.score,
    );
  }
}

class TrainingViewModel extends StateNotifier<TrainingState> {
  final SonicAudioService _audioService;
  final TrainingRepository _repository;
  
  TrainingViewModel(this._audioService, this._repository) : super(TrainingState());

  Future<void> startAutoExercise(String moduleId) async {
    // 1. Get mastery status
    final skillId = moduleId == 'm0' ? 'skill_dist' : 
                    (moduleId == 'm1' ? 'skill_dir' : 'skill_ten');
    final mastery = await _repository.getSkillStatus(skillId);

    // 2. Generate exercise
    ExerciseEntity exercise;
    if (moduleId == 'm0') {
      exercise = DynamicExerciseGenerator.generateDistance(mastery);
    } else if (moduleId == 'm1') {
      exercise = DynamicExerciseGenerator.generateDirection(mastery);
    } else {
      exercise = DynamicExerciseGenerator.generateTension(mastery);
    }

    // 3. Start
    await startExercise(exercise);
  }

  Future<void> startExercise(ExerciseEntity exercise) async {
    state = state.copyWith(status: TrainingStatus.playing, currentExercise: exercise);
    
    if (exercise is DistanceExercise) {
      await _audioService.playSequence(
        refFreq: exercise.referenceFrequency,
        targetFreq: exercise.targetFrequency,
      );
    } else if (exercise is DirectionExercise) {
      // For direction, we play start -> end
      await _audioService.playSequence(
        refFreq: exercise.referenceFrequency,
        targetFreq: exercise.targetFrequency,
        pauseSeconds: 0.1, // Shorter pause for direction
      );
    } else if (exercise is TensionExercise) {
      await _audioService.playTone(
        frequency: exercise.frequency,
        durationSeconds: 2.0, // Longer for tension
      );
    }
    
    state = state.copyWith(status: TrainingStatus.waitingForInput);
  }

  void submitResponse(String choice) {
    if (state.currentExercise == null) return;
    
    EvaluationResult result;
    
    if (state.currentExercise is DistanceExercise) {
      final exercise = state.currentExercise as DistanceExercise;
      result = SonicEvaluator.evaluateDistance(
        refFreq: exercise.referenceFrequency,
        toneAFreq: exercise.targetFrequency,
        toneBFreq: exercise.referenceFrequency,
        userChoice: choice,
      );
    } else if (state.currentExercise is DirectionExercise) {
      final exercise = state.currentExercise as DirectionExercise;
      result = SonicEvaluator.evaluateDirection(
        startFreq: exercise.referenceFrequency,
        endFreq: exercise.targetFrequency,
        userChoice: choice,
      );
    } else if (state.currentExercise is TensionExercise) {
      final exercise = state.currentExercise as TensionExercise;
      result = SonicEvaluator.evaluateTension(
        isStable: exercise.isStable,
        userChoice: choice,
      );
    } else {
      return;
    }
    
    state = state.copyWith(
      status: TrainingStatus.feedback,
      lastResult: result,
      score: result == EvaluationResult.correct ? state.score + 1 : state.score,
    );
  }

  Future<void> finishSession(String moduleId) async {
    final result = SessionResult(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      moduleId: moduleId,
      startTime: DateTime.now().subtract(const Duration(minutes: 5)),
      score: state.score,
    );
    await _repository.saveSession(result);
    state = state.copyWith(status: TrainingStatus.idle, score: 0);
  }

  void next() {
    state = state.copyWith(status: TrainingStatus.idle, lastResult: null);
  }
}

// ViewModel Provider
final sonicAudioServiceProvider = Provider((ref) => SonicAudioService());

final trainingViewModelProvider = StateNotifierProvider<TrainingViewModel, TrainingState>((ref) {
  final audioService = ref.watch(sonicAudioServiceProvider);
  final repository = ref.watch(trainingRepositoryProvider);
  return TrainingViewModel(audioService, repository);
});
