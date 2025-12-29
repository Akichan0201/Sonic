import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'sonic_database.g.dart';

class Modules extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get goal => text()();
  @override
  Set<Column> get primaryKey => {id};
}

class Skills extends Table {
  TextColumn get id => text()();
  TextColumn get moduleId => text().references(Modules, #id)();
  TextColumn get title => text()();
  @override
  Set<Column> get primaryKey => {id};
}

class Progress extends Table {
  TextColumn get skillId => text().references(Skills, #id)();
  TextColumn get status => text()(); // Emerging, Inconsistent, Stable
  @override
  Set<Column> get primaryKey => {skillId};
}

class Sessions extends Table {
  TextColumn get id => text()();
  TextColumn get moduleId => text().references(Modules, #id)();
  DateTimeColumn get startTime => dateTime()();
  TextColumn get status => text()(); // InProgress, Completed
  @override
  Set<Column> get primaryKey => {id};
}

class Reflections extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sessionId => text().references(Sessions, #id)();
  TextColumn get content => text().withLength(max: 140)();
}

@DriftDatabase(tables: [Modules, Skills, Progress, Sessions, Reflections])
class SonicDatabase extends _$SonicDatabase {
  SonicDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
        
        // Seed default modules
        await into(modules).insert(ModulesCompanion.insert(
          id: 'm0',
          title: 'DISTANCE',
          goal: 'Measure sensory distance from a reference tone.',
        ));
        await into(modules).insert(ModulesCompanion.insert(
          id: 'm1',
          title: 'DIRECTION',
          goal: 'Recognize the vector of pitch change (Ascent/Descent).',
        ));
        await into(modules).insert(ModulesCompanion.insert(
          id: 'm2',
          title: 'TENSION',
          goal: 'Identify tonal stability and resolution points.',
        ));

        // Seed default skills
        await into(skills).insert(SkillsCompanion.insert(id: 'skill_dist', moduleId: 'm0', title: 'Interval Recognition'));
        await into(skills).insert(SkillsCompanion.insert(id: 'skill_dir', moduleId: 'm1', title: 'Pitch Ascent/Descent'));
        await into(skills).insert(SkillsCompanion.insert(id: 'skill_ten', moduleId: 'm2', title: 'Stability Perception'));

        // Seed initial progress
        await into(progress).insert(ProgressCompanion.insert(skillId: 'skill_dist', status: 'Emerging'));
        await into(progress).insert(ProgressCompanion.insert(skillId: 'skill_dir', status: 'Emerging'));
        await into(progress).insert(ProgressCompanion.insert(skillId: 'skill_ten', status: 'Emerging'));
      },
      beforeOpen: (details) async {
        if (details.wasCreated) {
          // Additional startup logic if needed
        }
      },
    );
  }

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'sonic.sqlite'));
      return NativeDatabase(file);
    });
  }
}
