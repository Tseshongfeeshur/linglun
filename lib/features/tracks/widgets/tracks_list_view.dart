import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/sort/tracks_sort/sort_tracks.dart';
import 'package:linglun/core/processor/sort/tracks_sort/tracks_sort_provider.dart';
import 'package:linglun/core/repositories/tracks_repo/models/track_info.dart';
import 'package:linglun/core/repositories/tracks_stats_repo/tracks_stats_provider.dart';
import 'package:linglun/core/text/duration_formatting.dart';
import 'package:linglun/core/text/format_file_size.dart';
import 'package:linglun/core/widgets/artists_text.dart';
import 'package:linglun/core/widgets/cover/thumbnail/cover_thumbnail.dart';
import 'package:linglun/features/tracks/processor/group/group_tracks.dart';
import 'package:linglun/features/tracks/processor/group/letter_index_rail.dart';
import 'package:linglun/features/tracks/selector/select_provider.dart';
import 'package:linglun/features/tracks/widgets/show_letter_selecting_dialog.dart';
import 'package:linglun/features/tracks/widgets/show_track_info_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

/// 曲库列表。分组模式下把 {组名: 曲目们} 压平成一维列表
/// [组头(String), 曲目, 曲目, ..., 组头, 曲目, ...]，交给 ScrollablePositionedList
/// 渲染，右侧叠一个字母索引栏；不分组时用普通 ListView。
class TracksListView extends ConsumerStatefulWidget {
  final List<TrackListItemType> processedTracks;
  final bool isDense;

  const new({super.key, required this.processedTracks, required this.isDense});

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
                case final TrackListItem trackListItem:
                  return _TrackListItem(
                    track: trackListItem.track,
                    isDense: widget.isDense,
                  );
                case final TrackListGroupHead trackListGroupHead:
                  return _TrackListGroupHead(
                    letter: trackListGroupHead.group,
                    onTap: () async {
                      final selectedLetter = await showLetterSelectingDialog(
                        context,
                        items,
                        trackListGroupHead.group,
                      );
                      if (selectedLetter == null) return;

                      unawaited(
                        itemScrollController.scrollTo(
                          index: selectedLetter.index,
                          duration: 400.ms,
                          curve: Curves.easeInOutCubic,
                        ),
                      );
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
  final void Function() onTap;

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
  final bool isDense;
  final TrackInfo track;

  const new({required this.track, required this.isDense});

  static const double coverSize = 46.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: 触屏和鼠标不同的拖动区间选择逻辑
    final selecting = ref.watch(selectProvider.select((i) => i.selecting));
    final selected = ref.watch(
      selectProvider.select(
        (i) => i.selecting && i.selected.contains(track.sourceKey),
      ),
    );
    final sortState = ref.watch(tracksSortProvider);
    final playCount = sortState.method == TracksSort.playCount
        ? ref.watch(
            tracksStatsProvider.select(
              (stats) => stats.value?[track.sourceKey]?.playCount,
            ),
          )
        : null;
    String getTrailingText(TrackInfo track) => switch (sortState.method) {
      TracksSort.sizeBytes => formatFileSize(track.sizeBytes),
      TracksSort.playCount => playCount?.toString() ?? '',
      TracksSort.addTime => track.addTime.toString(),
      TracksSort.editTime => track.editTime.toString(),
      _ => track.duration.toClockString(),
    };

    final removed = track.removed;

    final scheme = Theme.of(context).colorScheme;

    // 封面
    final cover = CoverThumbnail(track: track, size: coverSize, circular: true);

    return ListTile(
      tileColor: selected ? scheme.secondaryContainer : null,
      leading: SizedBox(
        width: coverSize,
        height: coverSize,
        child: selecting
            ? Animate(
                target: selected ? 1 : 0,
                onInit: (controller) => controller.value = selected ? 1 : 0,
              ).custom(
                duration: 200.ms,
                curve: Curves.easeInOutCubic,
                builder: (context, progress, _) {
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      // 封面
                      Transform.scale(
                        scaleX: (1 - (progress * 2)).clamp(0, 1),
                        child: cover,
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
              )
            // 非多选时不套 Animate
            : cover,
      ),
      title: Text(
        track.title,
        maxLines: 1,
        style: TextStyle(
          overflow: TextOverflow.ellipsis,
          color: (selected ? scheme.onSecondaryContainer : scheme.onSurface)
              .withAlpha(removed ? 120 : 255),
        ),
      ),
      subtitle: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ArtistsText(artists: track.artists, removed: removed),
          ),
          if (track.album != null)
            Flexible(
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: ' · ',
                      style: TextStyle(
                        fontSize: 13,
                        color: scheme.onSurfaceVariant.withAlpha(
                          removed ? 80 : 140,
                        ),
                      ),
                    ),
                    TextSpan(
                      text: track.album,
                      style: TextStyle(
                        fontSize: 13,
                        color: scheme.onSurfaceVariant.withAlpha(
                          removed ? 120 : 255,
                        ),
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 20,
        children: [
          if (!isDense)
            Text(
              getTrailingText(track),
              style: TextStyle(
                color: scheme.onSurfaceVariant.withAlpha(removed ? 120 : 255),
              ),
            ),
          IconButton(
            onPressed: () => showTrackInfoBottomSheet(context, track),
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      // 是否为多选模式
      onTap: ref.read(selectProvider).selecting
          ? () {
              // 切换选中状态
              if (selected) {
                ref.read(selectProvider.notifier).remove([track.sourceKey]);
              } else {
                ref.read(selectProvider.notifier).select([track.sourceKey]);
              }
            }
          : () async {
              unawaited(
                ref
                    .read(tracksStatsRepoProvider)
                    .incrementPlayCount(track.sourceKey),
              );
            },
      // 长按进入多选模式并选中
      onLongPress: () {
        // 当前非多选模式才执行
        if (!ref.read(selectProvider).selecting) {
          ref.read(selectProvider.notifier).start();
          ref.read(selectProvider.notifier).select([track.sourceKey]);
        }
      },
    );
  }
}
