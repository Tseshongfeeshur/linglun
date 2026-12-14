import 'package:linglun/core/cover/thumbnail/cover_thumbnail.dart';
import 'package:linglun/core/text/format_track_count.dart';
import 'package:linglun/features/artists/artist_info.dart';
import 'package:material_ui/material_ui.dart';

class ArtistsListView extends StatelessWidget {
  final List<ArtistInfo> processedArtists;
  const new({super.key, required this.processedArtists});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: processedArtists.length,
      itemBuilder: ((context, index) {
        final artist = processedArtists[index];
        return ListTile(
          minTileHeight: 64,
          // TODO: [dup] ClipOval 包封面在 albums/artists/tracks/album_page 四
          //   处重复（clipBehavior 还不一致）→ 做一个 CoverAvatar，或给
          //   CoverThumbnail 加 circular 参数。
          leading: ClipOval(
            // TODO: [design] 艺术家封面取 tracks.first，其顺序取决于数据库读
            //   取顺序，所以封面会随扫描顺序变化；若这首没有专辑，还会命中
            //   md5('') 共享 key（见 thumbnail_cache.dart 的 FIXME）。可取“第
            //   一首有 albumKey 的曲目”或“曲目最多的专辑”。
            child: CoverThumbnail(track: artist.tracks.first, size: 46),
          ),
          title: Text(
            artist.name,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          trailing: SizedBox(
            width: 56,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text('${formatTrackCount(artist.tracks.length)} 首'),
            ),
          ),
        );
      }),
    );
  }
}
