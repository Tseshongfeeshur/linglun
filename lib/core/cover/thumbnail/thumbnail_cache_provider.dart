import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/cover/thumbnail/thumbnail_cache.dart';

final thumbnailCacheProvider = Provider<ThumbnailCache>(
  (ref) => ThumbnailCache(),
);
