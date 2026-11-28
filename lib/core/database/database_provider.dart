import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/database/database.dart';

final databaseProvider = Provider<LinglunDatabase>((ref) {
  final db = LinglunDatabase();
  ref.onDispose(db.close);
  return db;
});
