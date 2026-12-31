import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/widgets/cover/thumbnail/thumbnail_cache.dart';

final thumbnailCacheProvider = Provider<ThumbnailCache>(
  (ref) => ThumbnailCache(),
);
