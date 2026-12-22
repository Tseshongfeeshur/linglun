import 'package:drift/drift.dart';
import 'package:linglun/core/database/database.dart';

class SourcesRepo {
  final LinglunDatabase _db;
  new(this._db);

  Stream<Map<String, bool>> watchMap() =>
      _db.select(_db.sourcesTable).watch().map((rows) {
        final entries = rows.map((e) => MapEntry(e.uri, e.enabled));
        return Map.fromEntries(entries);
      });

  Future<void> ensureExists(String uri, bool enabled) async {
    await _db
        .into(_db.sourcesTable)
        .insert(
          SourcesTableCompanion.insert(uri: uri, enabled: enabled),
          // 重复目录静默丢弃
          mode: InsertMode.insertOrIgnore,
        );
  }

  Future<void> update(String uri, bool enabled) async {
    await (_db.update(_db.sourcesTable)..where((tbl) => tbl.uri.equals(uri)))
        .write(SourcesTableCompanion(enabled: Value(enabled)));
  }

  Future<void> delete(String uri) async {
    await (_db.delete(_db.sourcesTable)..where((t) => t.uri.equals(uri))).go();
  }
}
