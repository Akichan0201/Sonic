import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sonic/core/theme/sonic_theme.dart';
import 'package:sonic/shared/providers.dart';

class ReflectionScreen extends ConsumerStatefulWidget {
  final String sessionId;

  const ReflectionScreen({super.key, required this.sessionId});

  @override
  ConsumerState<ReflectionScreen> createState() => _ReflectionScreenState();
}

class _ReflectionScreenState extends ConsumerState<ReflectionScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('REFLECTION'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'What did you notice during this session?',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _controller,
              maxLength: 140,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'e.g., I struggled with small intervals...',
                filled: true,
                fillColor: SonicTheme.surface,
                border: OutlineInputBorder(borderSide: BorderSide.none),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: SonicTheme.primary,
                  foregroundColor: SonicTheme.background,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () async {
                  if (_controller.text.isNotEmpty) {
                    await ref.read(trainingRepositoryProvider).saveReflection(
                          widget.sessionId,
                          _controller.text,
                        );
                  }
                  if (mounted) Navigator.pop(context);
                },
                child: const Text('FINISH SESSION'),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('SKIP & EXIT', style: TextStyle(color: SonicTheme.textSecondary)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
