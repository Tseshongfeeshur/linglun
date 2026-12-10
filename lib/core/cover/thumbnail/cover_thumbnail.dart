import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  Widget buildIcon(BuildContext context, {bool loading = false}) => Padding(
    // 防止上层抗锯齿混色
    padding: const EdgeInsets.all(1),
    child: Container(
      decoration: BoxDecoration(
        // 根据加载情况和移除情况决定显示颜色
        color: loading
            ? Theme.of(context).colorScheme.surfaceContainerHigh
                  .withAlpha(widget.track.removed ? 120 : 255)
            : Theme.of(context).colorScheme.primaryContainer
                  .withAlpha(widget.track.removed ? 120 : 255),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(
          Icons.music_note,
          // 根据加载情况和移除情况决定显示颜色
          color: loading
              ? Theme.of(context).colorScheme.onSurface
                    .withAlpha(widget.track.removed ? 60 : 120)
              : Theme.of(context).colorScheme.onPrimaryContainer
                    .withAlpha(widget.track.removed ? 120 : 255),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    switch (coverResult) {
      case ThumbnailFound found:
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: ClipOval(
            clipBehavior: Clip.antiAlias,
            child: Image.file(
              found.file,
              frameBuilder: (context, child, frame, sync) {
                if (sync) return child;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    buildIcon(context, loading: true),
                    AnimatedOpacity(
                      opacity: frame == null ? 0 : 1,
                      duration: 100.ms,
                      child: child,
                    ),
                  ],
                );
              },
              errorBuilder: (context, error, stackTrace) => buildIcon(context),
              fit: BoxFit.cover,
              // 根据移除情况决定透明度
              color: Colors.white.withValues(
                alpha: widget.track.removed ? 0.4 : 1,
              ),
              colorBlendMode: BlendMode.modulate,
            ),
          ),
        );
      case ThumbnailNone() || ThumbnailFailed():
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: buildIcon(context),
        );

      case null:
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: buildIcon(context, loading: true),
        );
    }
  }
}
