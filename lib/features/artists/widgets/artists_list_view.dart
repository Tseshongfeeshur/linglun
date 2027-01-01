import 'package:linglun/core/repositories/tracks_repo/models/artist_info.dart';
import 'package:linglun/core/text/format_track_count.dart';
import 'package:linglun/core/widgets/cover/thumbnail/cover_thumbnail.dart';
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
          // TODO: [design] 艺术家封面取 tracks.first，其顺序取决于数据库读
          //   取顺序，所以封面会随扫描顺序变化；若这首没有专辑，还会命中
          //   md5('') 共享 key（见 thumbnail_cache.dart 的 FIXME）。可取“第
          //   一首有 albumKey 的曲目”或“曲目最多的专辑”。
          leading: CoverThumbnail(
            track: artist.tracks.first,
            size: 46,
            circular: true,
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
              child: Text('${formatCount(artist.tracks.length, 999)} 首'),
            ),
          ),
        );
      }),
    );
  }
}
