import 'dart:async';

import 'package:floor/floor.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

import '../models/visit_record.dart';
import 'visit_dao.dart';

part 'visit_database.g.dart';

@Database(version: 1, entities: [VisitRecord])
abstract class VisitDatabase extends FloorDatabase {
  VisitDao get visitDao;
}
