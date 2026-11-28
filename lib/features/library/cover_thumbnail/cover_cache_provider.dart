import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/features/library/cover_thumbnail/cover_thumbnail_cache.dart';

final coverCacheProvider = Provider<CoverThumbnailCache>(
  (ref) => CoverThumbnailCache(),
);
