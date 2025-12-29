import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sonic/features/training/domain/entities.dart';
import 'package:sonic/features/training/presentation/training_viewmodel.dart';
import 'package:sonic/core/theme/sonic_theme.dart';

import 'package:flutter/services.dart';
import 'package:sonic/features/training/presentation/reflection_screen.dart';

class TrainingScreen extends ConsumerWidget {
  final String moduleId;
  const TrainingScreen({super.key, required this.moduleId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(trainingViewModelProvider);
    final notifier = ref.read(trainingViewModelProvider.notifier);

    // Trigger haptic on feedback
    ref.listen(trainingViewModelProvider, (previous, next) {
      if (next.status == TrainingStatus.feedback && previous?.status != TrainingStatus.feedback) {
        HapticFeedback.mediumImpact();
      }
    });

    String title = 'TRAINING';
    if (moduleId == 'm0') title = 'DISTANCE';
    if (moduleId == 'm1') title = 'DIRECTION';
    if (moduleId == 'm2') title = 'TENSION';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () async {
            final sessionId = DateTime.now().millisecondsSinceEpoch.toString();
            await notifier.finishSession(moduleId);
            if (context.mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => ReflectionScreen(sessionId: sessionId),
                ),
              );
            }
          },
        ),
        title: Text(title),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(child: Text('SCORE: ${state.score}')),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: Padding(
          key: ValueKey(state.status),
          padding: const EdgeInsets.all(32.0),
          child: Column(
            children: [
              const Spacer(),
              if (state.status == TrainingStatus.idle)
                _ActionButton(
                  label: 'START NEXT',
                  onPressed: () => notifier.startAutoExercise(moduleId),
                ),
              if (state.status == TrainingStatus.playing)
                const Center(child: CircularProgressIndicator(color: SonicTheme.primary)),
              if (state.status == TrainingStatus.waitingForInput) ...[
                Text(
                  state.currentExercise?.type == ExerciseType.direction
                      ? 'What was the direction of the pitch change?'
                      : (state.currentExercise?.type == ExerciseType.tension
                          ? 'Is this sound stable or unstable?'
                          : 'Which tone was further from the reference?'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 48),
                if (state.status == TrainingStatus.waitingForInput) ...[
                  if (state.currentExercise?.type == ExerciseType.direction) ...[
                    _ChoiceButton(
                      label: 'UP',
                      onPressed: () => notifier.submitResponse('UP'),
                    ),
                    const SizedBox(height: 16),
                    _ChoiceButton(
                      label: 'DOWN',
                      onPressed: () => notifier.submitResponse('DOWN'),
                    ),
                  ] else if (state.currentExercise?.type == ExerciseType.tension) ...[
                    _ChoiceButton(
                      label: 'STABLE',
                      onPressed: () => notifier.submitResponse('STABLE'),
                    ),
                    const SizedBox(height: 16),
                    _ChoiceButton(
                      label: 'UNSTABLE',
                      onPressed: () => notifier.submitResponse('UNSTABLE'),
                    ),
                  ] else ...[
                    Row(
                      children: [
                        Expanded(
                          child: _ChoiceButton(
                            label: 'A',
                            onPressed: () => notifier.submitResponse('A'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _ChoiceButton(
                            label: 'B',
                            onPressed: () => notifier.submitResponse('B'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ],
              if (state.status == TrainingStatus.feedback) ...[
                _FeedbackDisplay(result: state.lastResult!),
                const SizedBox(height: 32),
                _ActionButton(label: 'CONTINUE', onPressed: notifier.next),
              ],
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _ChoiceButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: SonicTheme.surface,
        foregroundColor: SonicTheme.textPrimary,
        padding: const EdgeInsets.symmetric(vertical: 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      onPressed: onPressed,
      child: Text(label, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _ActionButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: SonicTheme.primary,
          foregroundColor: SonicTheme.background,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}

class _FeedbackDisplay extends StatelessWidget {
  final EvaluationResult result;

  const _FeedbackDisplay({required this.result});

  @override
  Widget build(BuildContext context) {
    final color = result == EvaluationResult.correct ? SonicTheme.accentCorrect : SonicTheme.accentOff;
    final text = result == EvaluationResult.correct ? 'CORRECT' : 'OFF';

    return Column(
      children: [
        Icon(result == EvaluationResult.correct ? Icons.check_circle : Icons.error, color: color, size: 64),
        const SizedBox(height: 16),
        Text(
          text,
          style: Theme.of(context).textTheme.displayLarge?.copyWith(color: color),
        ),
      ],
    );
  }
}
