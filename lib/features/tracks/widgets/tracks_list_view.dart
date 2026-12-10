import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/cover/thumbnail/cover_thumbnail.dart';
import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/core/text/format_duration.dart';
import 'package:linglun/features/tracks/selector/select_provider.dart';
import 'package:linglun/features/tracks/processor/group/group_tracks.dart';
import 'package:linglun/features/tracks/processor/sort/tracks_sort_provider.dart';
import 'package:linglun/features/tracks/processor/group/letter_index_rail.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:linglun/features/tracks/widgets/show_track_info_bottom_sheet.dart';
import 'package:linglun/features/tracks/widgets/show_letter_selecting_dialog.dart';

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
      tracksSortProvider.select((p) => p.method.shouldBeGrouped),
    );

    // FIXME: [dead] keyIndexList 一路传到 buildRailSlots，但它根本没用这个参
    //   数；每次 build 白遍历一遍所有条目。删掉。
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
                  return _TrackListItem(track: trackListItem.track);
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

                      // TODO: [perf] 组头对象自带 .index，弹窗直接返回组头/下
                      //   标，不用再按字母 O(n) indexWhere。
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
// TODO: [perf] 每项在 build 里都 context.layout（拖动窗口时所有可见项每帧重建
//   ），建议由父级读一次传下来；每项还有一个 Animate（AnimationController），
//   非多选时没必要。
class _TrackListItem extends ConsumerWidget {
  const new({required this.track});

  final TrackInfo track;
  final coverSize = 46.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: 触屏和鼠标不同的拖动区间选择逻辑
    // TODO: [perf] 监听整个选择状态：选中一首，所有可见项都重建。用
    //   `selectProvider.select((s) => s.selecting &&
    //   s.selected.contains(track.sourceKey))` 只关心自己；onTap 里再
    //   ref.read 取 selecting。
    final checkState = ref.watch(selectProvider);
    final checked =
        checkState.selecting && checkState.selected.contains(track.sourceKey);
    final removed = track.removed;

    // TODO: [clean] 这个 build 里 Theme.of(context) 调了十几次 → 先 `final
    //   scheme = Theme.of(context).colorScheme;`。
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
          ? Theme.of(context).colorScheme.secondaryContainer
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
                      child: ClipOval(
                        clipBehavior: Clip.antiAlias,
                        child: CoverThumbnail(track: track, size: coverSize),
                      ),
                    ),
                    // 多选标记
                    Transform.scale(
                      scaleX: ((progress - 0.5) * 2).clamp(0, 1),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          // TODO: [design] M3 下应取 colorScheme.primary（
                          //   primaryColor 是旧属性）。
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
        track.title,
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
      subtitle: track.artists.isEmpty
          ? Text('未知艺术家', style: artistsStyle)
          : RichText(
              text: TextSpan(
                style: artistsStyle,
                children: [
                  for (var i = 0; i < track.artists.length; i++)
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
                        TextSpan(text: track.artists[i]),
                      ],
                    ),
                  if (track.album != null)
                    TextSpan(
                      children: [
                        TextSpan(
                          text: ' - ',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface
                                .withAlpha(removed ? 60 : 120),
                          ),
                        ),
                        TextSpan(text: track.album),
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
              child: Text(formatDuration(track.durationMs)),
            ),
          IconButton(
            onPressed: () => showTrackInfoBottomSheet(context, track),
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      // 是否为多选模式
      onTap: checkState.selecting
          ? () {
              // 切换选中状态
              if (checked) {
                ref.read(selectProvider.notifier).remove([track.sourceKey]);
              } else {
                ref.read(selectProvider.notifier).select([track.sourceKey]);
              }
            }
          // TODO: [clean] 非多选时 onTap 是空实现：有水波纹但什么都不发生。暂
          //   未实现播放就传 null。
          : () {},
      // 长按进入多选模式并选中
      onLongPress: () {
        // 当前非多选模式才执行
        if (!checkState.selecting) {
          ref.read(selectProvider.notifier).start();
          ref.read(selectProvider.notifier).select([track.sourceKey]);
        }
      },
    );
  }
}
