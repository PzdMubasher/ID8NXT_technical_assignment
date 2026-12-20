// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'visit_database.dart';

// **************************************************************************
// FloorGenerator
// **************************************************************************

abstract class $VisitDatabaseBuilderContract {
  /// Adds migrations to the builder.
  $VisitDatabaseBuilderContract addMigrations(List<Migration> migrations);

  /// Adds a database [Callback] to the builder.
  $VisitDatabaseBuilderContract addCallback(Callback callback);

  /// Creates the database and initializes it.
  Future<VisitDatabase> build();
}

// ignore: avoid_classes_with_only_static_members
class $FloorVisitDatabase {
  /// Creates a database builder for a persistent database.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $VisitDatabaseBuilderContract databaseBuilder(String name) =>
      _$VisitDatabaseBuilder(name);

  /// Creates a database builder for an in memory database.
  /// Information stored in an in memory database disappears when the process is killed.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $VisitDatabaseBuilderContract inMemoryDatabaseBuilder() =>
      _$VisitDatabaseBuilder(null);
}

class _$VisitDatabaseBuilder implements $VisitDatabaseBuilderContract {
  _$VisitDatabaseBuilder(this.name);

  final String? name;

  final List<Migration> _migrations = [];

  Callback? _callback;

  @override
  $VisitDatabaseBuilderContract addMigrations(List<Migration> migrations) {
    _migrations.addAll(migrations);
    return this;
  }

  @override
  $VisitDatabaseBuilderContract addCallback(Callback callback) {
    _callback = callback;
    return this;
  }

  @override
  Future<VisitDatabase> build() async {
    final path = name != null
        ? await sqfliteDatabaseFactory.getDatabasePath(name!)
        : ':memory:';
    final database = _$VisitDatabase();
    database.database = await database.open(
      path,
      _migrations,
      _callback,
    );
    return database;
  }
}

class _$VisitDatabase extends VisitDatabase {
  _$VisitDatabase([StreamController<String>? listener]) {
    changeListener = listener ?? StreamController<String>.broadcast();
  }

  VisitDao? _visitDaoInstance;

  Future<sqflite.Database> open(
    String path,
    List<Migration> migrations, [
    Callback? callback,
  ]) async {
    final databaseOptions = sqflite.OpenDatabaseOptions(
      version: 2,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
        await callback?.onConfigure?.call(database);
      },
      onOpen: (database) async {
        await callback?.onOpen?.call(database);
      },
      onUpgrade: (database, startVersion, endVersion) async {
        await MigrationAdapter.runMigrations(
            database, startVersion, endVersion, migrations);

        await callback?.onUpgrade?.call(database, startVersion, endVersion);
      },
      onCreate: (database, version) async {
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `VisitRecord` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `shopName` TEXT NOT NULL, `outcome` TEXT NOT NULL, `note` TEXT NOT NULL, `visitedAtMillis` INTEGER NOT NULL, `syncStatus` TEXT NOT NULL, `photoPath` TEXT)');

        await callback?.onCreate?.call(database, version);
      },
    );
    return sqfliteDatabaseFactory.openDatabase(path, options: databaseOptions);
  }

  @override
  VisitDao get visitDao {
    return _visitDaoInstance ??= _$VisitDao(database, changeListener);
  }
}

class _$VisitDao extends VisitDao {
  _$VisitDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database, changeListener),
        _visitRecordInsertionAdapter = InsertionAdapter(
            database,
            'VisitRecord',
            (VisitRecord item) => <String, Object?>{
                  'id': item.id,
                  'shopName': item.shopName,
                  'outcome': item.outcome,
                  'note': item.note,
                  'visitedAtMillis': item.visitedAtMillis,
                  'syncStatus': item.syncStatus,
                  'photoPath': item.photoPath
                },
            changeListener);

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<VisitRecord> _visitRecordInsertionAdapter;

  @override
  Stream<List<VisitRecord>> watchToday() {
    return _queryAdapter.queryListStream(
        'SELECT * FROM VisitRecord WHERE date(visitedAtMillis / 1000, \'unixepoch\', \'localtime\') = date(\'now\', \'localtime\') ORDER BY visitedAtMillis DESC',
        mapper: (Map<String, Object?> row) => VisitRecord(
            id: row['id'] as int?,
            shopName: row['shopName'] as String,
            outcome: row['outcome'] as String,
            note: row['note'] as String,
            visitedAtMillis: row['visitedAtMillis'] as int,
            syncStatus: row['syncStatus'] as String,
            photoPath: row['photoPath'] as String?),
        queryableName: 'VisitRecord',
        isView: false);
  }

  @override
  Future<List<VisitRecord>> getUnsynced() async {
    return _queryAdapter.queryList(
        'SELECT * FROM VisitRecord WHERE syncStatus != \'synced\' ORDER BY visitedAtMillis ASC',
        mapper: (Map<String, Object?> row) => VisitRecord(
            id: row['id'] as int?,
            shopName: row['shopName'] as String,
            outcome: row['outcome'] as String,
            note: row['note'] as String,
            visitedAtMillis: row['visitedAtMillis'] as int,
            syncStatus: row['syncStatus'] as String,
            photoPath: row['photoPath'] as String?));
  }

  @override
  Future<void> updateStatus(
    int id,
    String status,
  ) async {
    await _queryAdapter.queryNoReturn(
        'UPDATE VisitRecord SET syncStatus = ?2 WHERE id = ?1',
        arguments: [id, status]);
  }

  @override
  Future<int> insertVisit(VisitRecord record) {
    return _visitRecordInsertionAdapter.insertAndReturnId(
        record, OnConflictStrategy.abort);
  }
}
