import 'package:linglun/core/cover/raw/cover.dart';
import 'package:linglun/core/cover/thumbnail/cover_thumbnail.dart';
import 'package:linglun/core/text/format_duration.dart';
import 'package:linglun/core/tracks_repo/album_info.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';
import 'package:linglun/core/widgets/artists_text.dart';
import 'package:material_ui/material_ui.dart';

// TODO: [clean] build 里没用 ref → StatelessWidget；_TrackListItem 同。
class AlbumPage extends StatelessWidget {
  final AlbumInfo album;
  const new({super.key, required this.album});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(title: const Text('专辑详情')),
      body: ListView(
        children: [
          // TODO: 响应式
          // FIXME: [design] 封面取 tracks.first：顺序是数据库读取顺序，且这首
          //   没内嵌封面时整页无封面（别的曲目有也不管）。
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

class _TrackListItem extends StatelessWidget {
  const new({required this.track});

  final TrackInfo track;
  static const double coverSize = 46.0;

  @override
  Widget build(BuildContext context) {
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
      subtitle: ArtistsText(artists: track.artists, removed: track.removed),
      trailing: Text(formatDuration(track.durationMs)),
    );
  }
}
