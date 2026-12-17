import 'package:sqflite/sqflite.dart';

import '../models/visit.dart';

class Visits {
  final Database db;
  Visits(this.db);

  static Future<Visits> open(DatabaseFactory factory, String path) async {
    final database = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute('ALTER TABLE visits ADD COLUMN photoPath TEXT');
          }
        },
        onCreate: (db, _) async {
          await db.execute('''CREATE TABLE visits (
          id TEXT PRIMARY KEY DEFAULT (lower(hex(randomblob(16)))),
          shop TEXT NOT NULL, outcome TEXT NOT NULL, note TEXT NOT NULL,
          visited INTEGER NOT NULL, attempts INTEGER NOT NULL DEFAULT 0,
          due INTEGER NOT NULL DEFAULT 0, synced INTEGER, photoPath TEXT)''');
        },
      ),
    );
    return Visits(database);
  }

  Future<void> add(
    String shop,
    String outcome,
    String note,
    DateTime time, [
    String? photoPath,
  ]) async {
    await db.insert('visits', {
      'shop': shop,
      'outcome': outcome,
      'note': note,
      'visited': time.millisecondsSinceEpoch,
      'photoPath': photoPath,
    });
  }

  Future<List<Visit>> today(DateTime now) async {
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day + 1);
    return (await db.query(
      'visits',
      where: 'visited >= ? AND visited < ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'visited DESC, rowid DESC',
    )).map(Visit.new).toList();
  }

  Future<List<Visit>> due(DateTime now) async => (await db.query(
    'visits',
    where: 'synced IS NULL AND due <= ?',
    whereArgs: [now.millisecondsSinceEpoch],
    orderBy: 'visited',
  )).map(Visit.new).toList();

  Future<void> update(String id, Map<String, Object?> values) async {
    await db.update('visits', values, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> makeDueNow() =>
      db.update('visits', {'due': 0}, where: 'synced IS NULL').then((_) {});
}
