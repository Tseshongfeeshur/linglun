import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/features/sources/sources_repo.dart';
import 'package:linglun/core/database/database_provider.dart';

// 与仓库通信
final sourcesRepoProvider = Provider<SourcesRepo>((ref) {
  final db = ref.watch(databaseProvider);
  return SourcesRepo(db);
});

final sourcesProvider = StreamProvider<Map<String, bool>>(
  (ref) => ref.watch(sourcesRepoProvider).watchMap(),
);
