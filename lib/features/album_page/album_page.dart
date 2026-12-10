import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/cover/raw/cover.dart';
import 'package:linglun/core/cover/thumbnail/cover_thumbnail.dart';
import 'package:linglun/core/text/format_duration.dart';
import 'package:linglun/core/tracks_repo/album_info.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';
import 'package:material_ui/material_ui.dart';

// TODO: [clean] build 里没用 ref → StatelessWidget；_TrackListItem 同。
class AlbumPage extends ConsumerWidget {
  final AlbumInfo album;
  const new({super.key, required this.album});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: [clean] 其它页面都设了 backgroundColor: surface，这里没设；AppBar
    //   标题固定“专辑详情”，可改成专辑名。
    return Scaffold(
      appBar: AppBar(title: const Text('专辑详情')),
      body: ListView(
        children: [
          // TODO: 响应式
          // FIXME: [design] 封面取 tracks.first：顺序是数据库读取顺序，且这首
          //   没内嵌封面时整页无封面（别的曲目有也不管）。Cover 的
          //   AspectRatio 在宽屏会撑到整个页面宽度（已有 TODO）。
          Cover(track: album.tracks.first),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  album.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight(600),
                  ),
                ),
                Text(
                  // TODO: [clean] 文案与列表页的“未知艺术家”不一致。
                  album.artist ?? '未知专辑艺术家',
                  style: TextStyle(
                    fontSize: 18,
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
          // TODO: [design] 曲目顺序是扫描入库顺序，不是碟号/音轨号（你已记了
          //   缺 trackNumber/discNumber：Tracks 加列 + SimpleTag/NewTrackInfo
          //   带上 + onUpgrade 迁移，见 database.dart）。另外
          //   ListView(children:) 一次性构建所有曲目，专辑小没问题，规范写法
          //   是 ListView.builder / Sliver。
          ...album.tracks.map((track) => _TrackListItem(track: track)),
        ],
      ),
    );
  }
}

// TODO: [dup] 与 tracks_list_view.dart 的 _TrackListItem 同名，副标题的艺术家
//   RichText 几乎逐行相同 → 抽 ArtistsText(artists) 公共组件。
class _TrackListItem extends ConsumerWidget {
  const new({required this.track});

  final TrackInfo track;
  // TODO: [clean] 应为 static const double coverSize。tracks_list_view 里同样
  //   。
  final coverSize = 46.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artistsStyle = TextStyle(
      fontSize: 13,
      color: Theme.of(context).colorScheme.onSecondaryContainer,
    );

    return ListTile(
      leading: SizedBox(
        width: coverSize,
        height: coverSize,
        child: ClipOval(
          clipBehavior: Clip.antiAlias,
          child: CoverThumbnail(track: track, size: coverSize),
        ),
      ),
      title: Text(
        track.title,
        maxLines: 1,
        style: const TextStyle(overflow: TextOverflow.ellipsis),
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
                                  .withAlpha(120),
                            ),
                          ),
                        TextSpan(text: track.artists[i]),
                      ],
                    ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
      trailing: Text(formatDuration(track.durationMs)),
    );
  }
}
