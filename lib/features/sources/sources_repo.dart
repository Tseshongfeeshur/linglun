import 'package:drift/drift.dart';
import 'package:linglun/core/database/database.dart';

class SourcesRepo {
  final LinglunDatabase db;
  new(this.db);

  Stream<Map<String, bool>> watchMap() =>
      db.select(db.sources).watch().asyncMap((rows) {
        final entries = rows.map((e) => MapEntry(e.uri, e.enabled));
        return Map.fromEntries(entries);
      });

  Future<void> insert(String uri, bool init) async {
    await db
        .into(db.sources)
        .insert(
          SourcesCompanion.insert(uri: uri, enabled: init),
          // 重复目录静默丢弃
          mode: InsertMode.insertOrIgnore,
        );
  }

  Future<void> update(String uri, bool target) async {
    await (db.update(db.sources)..where((tbl) => tbl.uri.equals(uri))).write(
      SourcesCompanion(enabled: Value(target)),
    );
  }

  Future<void> delete(String uri) async {
    await db.transaction(() async {
      final row = await (db.select(
        db.sources,
      )..where((tbl) => tbl.uri.equals(uri))).getSingleOrNull();
      if (row != null) {
        await db.delete(db.sources).delete(row);
      }
    });
  }
}
