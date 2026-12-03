import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/core/text/format_duration.dart';
import 'package:linglun/features/library/cover_thumbnail/cover_result.dart';
import 'package:linglun/features/library/selector/select_provider.dart';
import 'package:linglun/features/library/processer/group/group_tracks.dart';
import 'package:linglun/features/library/cover_thumbnail/cover_cache_provider.dart';
import 'package:linglun/features/library/processer/sort/sort_provider.dart';
import 'package:linglun/features/library/processer/group/letter_index_rail/letter_index_rail.dart';
import 'package:linglun/features/library/cover_thumbnail/cover_thumbnail_cache.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:linglun/features/library/widgets/show_track_info_bottom_sheet.dart';
import 'package:linglun/features/library/widgets/show_letter_selecting_dialog.dart';

import 'package:linglun/core/tracks_repo/track_info.dart';

import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

/// 曲库列表。分组模式下把 {组名: 曲目们} 压平成一维列表
/// [组头(String), 曲目, 曲目, ..., 组头, 曲目, ...]，交给 ScrollablePositionedList
/// 渲染，右侧叠一个字母索引栏；不分组时用普通 ListView。
class TracksListView extends ConsumerStatefulWidget {
  final List<TrackListItemType> processedTracks;

  const new({super.key, required this.processedTracks});

  @override
  ConsumerState<TracksListView> createState() => _TracksListViewState();
}

class _TracksListViewState extends ConsumerState<TracksListView> {
  final ItemScrollController itemScrollController = ItemScrollController();

  @override
  Widget build(BuildContext context) {
    final items = widget.processedTracks;
    final hasGroups = ref.watch(
      sortProvider.select((p) => p.method.shouldBeGrouped),
    );

    final keyIndexList = items
        .whereType<TrackListGroupHead>()
        .map((item) => item.index)
        .toList();

    return Stack(
      fit: StackFit.expand,
      children: [
        ScrollConfiguration(
          // 分组模式下关闭系统滚动条（右侧由字母索引栏代替）。
          behavior: hasGroups
              ? ScrollConfiguration.of(context).copyWith(scrollbars: false)
              : ScrollConfiguration.of(context),
          child: ScrollablePositionedList.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              switch (items[index]) {
                case TrackListItem trackListItem:
                  return _TrackListItem(trackInfo: trackListItem.track);
                case TrackListGroupHead trackListGroupHead:
                  return _TrackListGroupHead(
                    letter: trackListGroupHead.group,
                    onTap: () async {
                      var selectedLetter = await showLetterSelectingDialog(
                        context,
                        items,
                        trackListGroupHead.group,
                      );
                      if (selectedLetter == null) return;

                      final listIndex = items.indexWhere(
                        (i) =>
                            i is TrackListGroupHead &&
                            i.group == selectedLetter,
                      );
                      if (listIndex != -1) {
                        itemScrollController.scrollTo(
                          index: listIndex,
                          duration: 400.ms,
                          curve: Curves.easeInOutCubic,
                        );
                      }
                    },
                  );
              }
            },
            itemScrollController: itemScrollController,
          ),
        ),
        // 字母索引栏，叠在列表右侧。
        if (hasGroups)
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            child: Align(
              alignment: Alignment.centerRight,
              child: LetterIndexRail(
                processedTracks: items,
                itemScrollController: itemScrollController,
                keyIndexList: keyIndexList,
              ),
            ),
          ),
      ],
    );
  }
}

/// 组头。点击后弹出分组选择框，选中后跳转到该组。
class _TrackListGroupHead extends StatelessWidget {
  final String letter;
  final Function() onTap;

  const new({required this.letter, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: 0,
      minVerticalPadding: 0,
      title: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Text(
          letter,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withAlpha(180),
          ),
        ),
      ),
      onTap: onTap,
    );
  }
}

/// 一首歌的列表项。已被标记 removed（磁盘上找不到）的半透明显示。
class _TrackListItem extends ConsumerWidget {
  const new({required this.trackInfo});

  final TrackInfo trackInfo;
  final coverSize = 46.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: 触屏和鼠标不同的拖动区间选择逻辑
    // TODO: 拦截返回，有项目时提示，然后退出多选模式
    final checkState = ref.watch(selectProvider);
    final checked =
        checkState.selecting &&
        checkState.selected.contains(trackInfo.sourceKey);
    final removed = trackInfo.removed;

    final artistsStyle = TextStyle(
      fontSize: 13,
      color: Theme.of(context).colorScheme.onSecondaryContainer
          .withAlpha(removed ? 120 : 255),
      decoration: removed ? TextDecoration.lineThrough : null,
      decorationColor: Theme.of(context).colorScheme.onSecondaryContainer
          .withAlpha(160),
    );

    return ListTile(
      tileColor: checked
          ? Theme.of(context).colorScheme.surfaceContainerHighest
          : null,
      leading: SizedBox(
        width: coverSize,
        height: coverSize,
        child:
            Animate(
              target: checked ? 1 : 0,
              onInit: (controller) => controller.value = checked ? 1 : 0,
            ).custom(
              duration: 200.ms,
              curve: Curves.easeInOutCubic,
              builder: (context, progress, child) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    // 封面
                    Transform.scale(
                      scaleX: (1 - (progress * 2)).clamp(0, 1),
                      child: CoverImage(track: trackInfo),
                    ),
                    // 多选标记
                    Transform.scale(
                      scaleX: ((progress - 0.5) * 2).clamp(0, 1),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Theme.of(context).primaryColor,
                        ),
                        child: Center(
                          child: Icon(
                            Icons.check,
                            color: Theme.of(context).colorScheme.onPrimary,
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
      ),
      title: Text(
        trackInfo.title,
        maxLines: 1,
        style: TextStyle(
          overflow: TextOverflow.ellipsis,
          color:
              (checked
                      ? Theme.of(context).colorScheme.onSecondaryContainer
                      : Theme.of(context).colorScheme.onSurface)
                  .withAlpha(removed ? 120 : 255),
          decoration: removed ? TextDecoration.lineThrough : null,
          decorationColor:
              (checked
                      ? Theme.of(context).colorScheme.onSecondaryContainer
                      : Theme.of(context).colorScheme.onSurface)
                  .withAlpha(160),
        ),
      ),
      subtitle: trackInfo.artists.isEmpty
          ? Text('未知艺术家', style: artistsStyle)
          : RichText(
              text: TextSpan(
                style: artistsStyle,
                children: [
                  for (var i = 0; i < trackInfo.artists.length; i++)
                    TextSpan(
                      children: [
                        if (i != 0)
                          TextSpan(
                            text: ' / ',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface
                                  .withAlpha(removed ? 60 : 120),
                            ),
                          ),
                        TextSpan(text: trackInfo.artists[i]),
                      ],
                    ),
                  if (trackInfo.album != null)
                    TextSpan(
                      children: [
                        TextSpan(
                          text: ' - ',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface
                                .withAlpha(removed ? 60 : 120),
                          ),
                        ),
                        TextSpan(text: trackInfo.album),
                      ],
                    ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (context.layout != WindowLayout.phone)
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Text(formatDuration(trackInfo.durationMs)),
            ),
          IconButton(
            onPressed: () => showTrackInfoBottomSheet(context, trackInfo),
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      // 是否为多选模式
      onTap: checkState.selecting
          ? () {
              // 切换选中状态
              if (checked) {
                ref.read(selectProvider.notifier).remove([trackInfo.sourceKey]);
              } else {
                ref.read(selectProvider.notifier).select([trackInfo.sourceKey]);
              }
            }
          : () {},
      // 长按进入多选模式并选中
      onLongPress: () {
        // 当前非多选模式才执行
        if (!checkState.selecting) {
          ref.read(selectProvider.notifier).start();
          ref.read(selectProvider.notifier).select([trackInfo.sourceKey]);
        }
      },
    );
  }
}

class CoverImage extends ConsumerStatefulWidget {
  const new({super.key, required this.track});

  final TrackInfo track;

  @override
  ConsumerState<CoverImage> createState() => _CoverImageState();
}

class _CoverImageState extends ConsumerState<CoverImage> {
  late CoverThumbnailCache cache;
  CoverResult? coverResult;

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
          setState(() => coverResult = CoverFailed());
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
  void didUpdateWidget(CoverImage oldWidget) {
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
      case CoverFound found:
        return ClipOval(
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
        );
      case CoverNone() || CoverFailed():
        return buildIcon(context);

      case null:
        return buildIcon(context, loading: true);
    }
  }
}
