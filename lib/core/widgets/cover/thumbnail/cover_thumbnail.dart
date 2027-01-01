import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/repositories/tracks_repo/models/track_info.dart';
import 'package:linglun/core/widgets/cover/empty_cover.dart';
import 'package:linglun/core/widgets/cover/thumbnail/thumbnail_cache.dart';
import 'package:linglun/core/widgets/cover/thumbnail/thumbnail_cache_provider.dart';
import 'package:linglun/core/widgets/cover/thumbnail/thumbnail_result.dart';
import 'package:material_ui/material_ui.dart';

class CoverThumbnail extends ConsumerStatefulWidget {
  final TrackInfo track;
  final double size;
  final bool circular;

  const new({
    super.key,
    required this.track,
    required this.size,
    this.circular = false,
  });

  @override
  ConsumerState<CoverThumbnail> createState() => _CoverThumbnailState();
}

class _CoverThumbnailState extends ConsumerState<CoverThumbnail> {
  late ThumbnailCache cache;
  ThumbnailResult? coverResult;

  Future<void> _load() async {
    final track = widget.track;
    // 先尝试命中内存
    coverResult = cache.peek(track);
    if (coverResult == null) {
      // 内存中没有则找缓存和源文件
      try {
        final result = await cache.get(track);
        // 检查组件是否还在，要显示的歌曲是否没变
        if (mounted && cache.keyOf(widget.track) == cache.keyOf(track)) {
          setState(() => coverResult = result);
        }
      } catch (error, stack) {
        debugPrintStack(stackTrace: stack, label: error.toString());
        if (mounted && cache.keyOf(widget.track) == cache.keyOf(track)) {
          setState(() => coverResult = ThumbnailFailed());
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    cache = ref.read(thumbnailCacheProvider);
    unawaited(_load());
  }

  @override
  void didUpdateWidget(CoverThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 同一个 State 被复用来显示另一首歌时，才重新请求
    if (cache.keyOf(oldWidget.track) != cache.keyOf(widget.track)) {
      unawaited(_load());
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget cover;
    switch (coverResult) {
      case final ThumbnailFound found:
        cover = SizedBox(
          width: widget.size,
          height: widget.size,
          child: Image.file(
            found.file,
            cacheWidth: (widget.size * MediaQuery.devicePixelRatioOf(context))
                .round(),
            frameBuilder: (context, child, frame, sync) {
              if (sync) return child;
              return Stack(
                fit: StackFit.expand,
                children: [
                  const EmptyCover(loading: true),
                  AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: 100.ms,
                    child: child,
                  ),
                ],
              );
            },
            errorBuilder: (context, error, stackTrace) => const EmptyCover(),
            fit: BoxFit.cover,
          ),
        );
      case ThumbnailNone() || ThumbnailFailed():
        cover = SizedBox(
          width: widget.size,
          height: widget.size,
          child: const EmptyCover(),
        );

      case null:
        cover = SizedBox(
          width: widget.size,
          height: widget.size,
          child: const EmptyCover(loading: true),
        );
    }

    final clippedCover = widget.circular
        ? ClipOval(clipBehavior: Clip.antiAlias, child: cover)
        : cover;

    return widget.track.removed
        ? Opacity(opacity: 0.5, child: clippedCover)
        : clippedCover;
  }
}
