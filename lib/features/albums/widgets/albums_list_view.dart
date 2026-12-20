import 'package:linglun/core/cover/thumbnail/cover_thumbnail.dart';
import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/core/text/duration_formatting.dart';
import 'package:linglun/core/text/format_track_count.dart';
import 'package:linglun/core/tracks_repo/album_info.dart';
import 'package:linglun/core/widgets/artists_text.dart';
import 'package:linglun/features/album_page/album_page.dart';
import 'package:material_ui/material_ui.dart';

class AlbumsListView extends StatelessWidget {
  final List<AlbumInfo> processedAlbums;
  const new({super.key, required this.processedAlbums});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: processedAlbums.length,
      itemBuilder: ((context, index) {
        final album = processedAlbums[index];
        return ListTile(
          leading: CoverThumbnail(
            track: album.tracks.first,
            size: 46,
            circular: true,
          ),

          title: Text(
            album.title,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          subtitle: ArtistsText(
            artists: [if (album.artist != null) album.artist!],
            removed: false,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (context.layout != WindowLayout.phone)
                Text(album.duration.toClockString()),
              SizedBox(
                width: 56,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text('${formatTrackCount(album.tracks.length)} 首'),
                ),
              ),
            ],
          ),
          // TODO: [design] 直接传整个 AlbumInfo（见 album_info.dart）。
          // TODO: 在 Frame 内部 push 会整页覆盖抽屉（桌面端常驻的抽屉也会消失），接
          // go_router 时改成 ShellRoute/嵌套导航。
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AlbumPage(album: album)),
          ),
        );
      }),
    );
  }
}
