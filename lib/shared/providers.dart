import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sonic/core/database/sonic_database.dart';
import 'package:sonic/features/training/data/training_repository.dart';

// Database Provider
final databaseProvider = Provider<SonicDatabase>((ref) {
  final db = SonicDatabase();
  ref.onDispose(() => db.close());
  return db;
});

// Repository Provider
final trainingRepositoryProvider = Provider<TrainingRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return TrainingRepositoryImpl(db);
});
