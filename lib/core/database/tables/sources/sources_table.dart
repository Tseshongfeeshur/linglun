import 'package:drift/drift.dart';

class SourcesTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  // 用于读写
  TextColumn get uri => text().unique()();

  // 是否被勾选
  BoolColumn get enabled => boolean()();
}
