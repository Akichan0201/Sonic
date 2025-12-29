import 'package:flutter/material.dart';
import 'package:sonic/features/training/presentation/training_screen.dart';
import 'package:sonic/features/progress/presentation/progress_screen.dart';

class ModuleSelectorScreen extends StatelessWidget {
  const ModuleSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final modules = [
      {'id': 'm0', 'title': 'Module 0 — Distance', 'goal': 'Identify pitch distance'},
      {'id': 'm1', 'title': 'Module 1 — Direction', 'goal': 'Identify pitch direction'},
      {'id': 'm2', 'title': 'Module 2 — Tension', 'goal': 'Feel stability'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('CHOOSE SESSION'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProgressScreen()),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(24),
        itemCount: modules.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final module = modules[index];
          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TrainingScreen(moduleId: module['id']!),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    module['title']!,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    module['goal']!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
