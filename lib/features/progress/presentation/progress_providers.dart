import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sonic/features/training/domain/entities.dart';
import 'package:sonic/shared/providers.dart';

final skillStatusProvider = FutureProvider.family<SkillStatus, String>((ref, skillId) async {
  final repository = ref.watch(trainingRepositoryProvider);
  return repository.getSkillStatus(skillId);
});

// A provider that fetches all relevant skills for the progress screen
final allSkillsProgressProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository = ref.watch(trainingRepositoryProvider);
  
  // These would ideally come from the database too
  final skills = [
    {'module': 'Distance', 'skillId': 'skill_dist', 'name': 'Interval Recognition'},
    {'module': 'Direction', 'skillId': 'skill_dir', 'name': 'Pitch Ascent/Descent'},
    {'module': 'Tension', 'skillId': 'skill_ten', 'name': 'Stability Perception'},
  ];

  final List<Map<String, dynamic>> result = [];
  for (var s in skills) {
    final status = await repository.getSkillStatus(s['skillId'] as String);
    result.add({
      'module': s['module'],
      'skill': s['name'],
      'status': status,
    });
  }
  return result;
});
