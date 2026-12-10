import 'package:drift/drift.dart';
import 'package:linglun/core/database/database.dart';

class SourcesRepo {
  // TODO: [naming] TracksRepo 里叫 _db，这里是公开的 db，统一为私有。
  final LinglunDatabase db;
  new(this.db);

  Stream<Map<String, bool>> watchMap() =>
      // TODO: [clean] 回调是同步的，用 .map 即可。
      db.select(db.sources).watch().asyncMap((rows) {
        final entries = rows.map((e) => MapEntry(e.uri, e.enabled));
        return Map.fromEntries(entries);
      });

  // TODO: [naming] init → enabled。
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

  // TODO: [clean] 事务里先 select 再 delete 是多余的 →
  //   `(db.delete(db.sources)..where((t) => t.uri.equals(uri))).go()`。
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
