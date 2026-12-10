import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/cover/empty_cover.dart';
import 'package:linglun/core/cover/thumbnail/thumbnail_cache_provider.dart';
import 'package:linglun/core/cover/thumbnail/thumbnail_result.dart';
import 'package:linglun/core/cover/thumbnail/thumbnail_cache.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';
import 'package:material_ui/material_ui.dart';

class CoverThumbnail extends ConsumerStatefulWidget {
  const new({super.key, required this.track, required this.size});

  final TrackInfo track;
  final double size;

  @override
  ConsumerState<CoverThumbnail> createState() => _CoverThumbnailState();
}

class _CoverThumbnailState extends ConsumerState<CoverThumbnail> {
  late ThumbnailCache cache;
  ThumbnailResult? coverResult;

  // TODO: [perf] 一次 _load 最多算 4 次 md5（peek、两次比较…），
  //   didUpdateWidget 再 2 次，列表滚动时每项都在算，见 thumbnail_cache.dart
  //   。
  Future<void> _load() async {
    final track = widget.track;
    // 先尝试命中内存
    coverResult = cache.peekCoverThumbnail(track);
    if (coverResult == null) {
      // 内存中没有则找缓存和源文件
      try {
        final result = await cache.getCoverThumbnail(track);
        // 检查组件是否还在，要显示的歌曲是否没变
        if (mounted &&
            cache.coverThumbnailKeyOf(widget.track) ==
                cache.coverThumbnailKeyOf(track)) {
          setState(() => coverResult = result);
        }
      } catch (e) {
        if (mounted &&
            cache.coverThumbnailKeyOf(widget.track) ==
                cache.coverThumbnailKeyOf(track)) {
          setState(() => coverResult = ThumbnailFailed());
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    cache = ref.read(coverCacheProvider);
    _load();
  }

  @override
  void didUpdateWidget(CoverThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 同一个 State 被复用来显示另一首歌时，才重新请求
    if (cache.coverThumbnailKeyOf(oldWidget.track) !=
        cache.coverThumbnailKeyOf(widget.track)) {
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (coverResult) {
      case ThumbnailFound found:
        return SizedBox(
          width: widget.size,
          height: widget.size,
          // TODO: [perf] 没设 cacheWidth：300px 的缩略图在 46px 的格子里按原
          //   尺寸解码。加 `cacheWidth: (size *
          //   MediaQuery.devicePixelRatioOf(context)).round()`。
          child: Image.file(
            found.file,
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
            // 根据移除情况决定透明度
            color: Colors.white.withValues(
              alpha: widget.track.removed ? 0.4 : 1,
            ),
            colorBlendMode: BlendMode.modulate,
          ),
        );
      // FIXME: [bug] 重构后 EmptyCover 没再传 removed：已移除曲目没有封面时不
      //   再半透明（旧版 buildIcon 有）。EmptyCover 已支持 removed，这里三处
      //   都没传（所以也不能是 const）。
      case ThumbnailNone() || ThumbnailFailed():
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: const EmptyCover(),
        );

      case null:
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: const EmptyCover(loading: true),
        );
    }
  }
}
