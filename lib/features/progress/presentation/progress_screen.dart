import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sonic/core/theme/sonic_theme.dart';
import 'package:sonic/features/training/domain/entities.dart';
import 'package:sonic/features/progress/presentation/progress_providers.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(allSkillsProgressProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('PROGRESS')),
      body: progressAsync.when(
        data: (progressData) => ListView.separated(
          padding: const EdgeInsets.all(24),
          itemCount: progressData.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = progressData[index];
            final status = item['status'] as SkillStatus;
            
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: SonicTheme.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['module'] as String,
                          style: TextStyle(color: SonicTheme.textSecondary, fontSize: 12),
                        ),
                        Text(
                          item['skill'] as String,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                  _StatusBadge(status: status),
                ],
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator(color: SonicTheme.primary)),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final SkillStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (status) {
      case SkillStatus.stable:
        color = SonicTheme.accentCorrect;
        label = 'STABLE';
        break;
      case SkillStatus.inconsistent:
        color = SonicTheme.accentOff;
        label = 'INCONSISTENT';
        break;
      case SkillStatus.emerging:
        color = SonicTheme.textSecondary;
        label = 'EMERGING';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
