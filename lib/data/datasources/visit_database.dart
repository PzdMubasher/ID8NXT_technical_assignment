import 'dart:async';

import 'package:floor/floor.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

import '../models/visit_record.dart';
import 'visit_dao.dart';

part 'visit_database.g.dart';

@Database(version: 2, entities: [VisitRecord])
abstract class VisitDatabase extends FloorDatabase {
  VisitDao get visitDao;

  static final Migration _migration1to2 = Migration(1, 2, (database) async {
    await database.execute('ALTER TABLE VisitRecord ADD COLUMN photoPath TEXT');
  });

  static Future<VisitDatabase> getDbInstance() async {
    return await $FloorVisitDatabase
        .databaseBuilder('visit_database.db')
        .addMigrations([_migration1to2]).build();
  }
}
