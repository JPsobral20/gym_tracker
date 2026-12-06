import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class Exercises extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text().withLength(
    min: 1,
    max: 100,
  )();

  TextColumn get muscleGroup => text()();

  TextColumn get equipment => text().withDefault(
    const Constant('None'),
  )();

  TextColumn get notes => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(
    currentDateAndTime,
  )();
}

@DriftDatabase(tables: [Exercises])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'gym_tracker'));

  @override
  int get schemaVersion => 1;
}