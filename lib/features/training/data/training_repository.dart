import 'package:sonic/core/database/sonic_database.dart';
import 'package:sonic/features/training/domain/entities.dart';
import 'package:drift/drift.dart';

abstract class TrainingRepository {
  Future<void> saveSession(SessionResult result);
  Future<void> saveReflection(String sessionId, String content);
  Future<List<ModuleEntity>> getModules();
  Future<SkillStatus> getSkillStatus(String skillId);
}

class TrainingRepositoryImpl implements TrainingRepository {
  final SonicDatabase _db;

  TrainingRepositoryImpl(this._db);

  @override
  Future<void> saveSession(SessionResult result) async {
    await _db.transaction(() async {
      await _db.into(_db.sessions).insert(
            SessionsCompanion.insert(
              id: result.id,
              moduleId: result.moduleId,
              startTime: result.startTime,
              status: 'Completed',
            ),
          );

      // Simple heuristic: if score is good, update progress
      // (This would be more granular in a production app)
      // Note: We need a skillId to update progress. 
      // For m0, let's assume 'skill_dist'
      final skillId = result.moduleId == 'm0' ? 'skill_dist' : 
                      (result.moduleId == 'm1' ? 'skill_dir' : 'skill_ten');
      
      final current = await (_db.select(_db.progress)..where((t) => t.skillId.equals(skillId))).getSingleOrNull();
      
      String newStatus = 'Emerging';
      if (result.score >= 8) newStatus = 'Stable';
      else if (result.score >= 4) newStatus = 'Inconsistent';

      if (current == null) {
        await _db.into(_db.progress).insert(ProgressCompanion.insert(
          skillId: skillId,
          status: newStatus,
        ));
      } else {
        await (_db.update(_db.progress)..where((t) => t.skillId.equals(skillId)))
            .write(ProgressCompanion(status: Value(newStatus)));
      }
    });
  }

  @override
  Future<void> saveReflection(String sessionId, String content) async {
    await _db.into(_db.reflections).insert(
          ReflectionsCompanion.insert(
            sessionId: sessionId,
            content: content,
          ),
        );
  }

  @override
  Future<List<ModuleEntity>> getModules() async {
    final modules = await _db.select(_db.modules).get();
    
    return modules.map((m) => ModuleEntity(
      id: m.id,
      title: m.title,
      goal: m.goal,
      skills: [], // Simplified for now
    )).toList();
  }

  @override
  Future<SkillStatus> getSkillStatus(String skillId) async {
    final progress = await (_db.select(_db.progress)..where((t) => t.skillId.equals(skillId))).getSingleOrNull();
    
    if (progress == null) return SkillStatus.emerging;
    
    switch (progress.status) {
      case 'Stable': return SkillStatus.stable;
      case 'Inconsistent': return SkillStatus.inconsistent;
      default: return SkillStatus.emerging;
    }
  }
}
