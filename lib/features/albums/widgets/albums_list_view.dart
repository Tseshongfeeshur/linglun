import 'package:linglun/core/cover/thumbnail/cover_thumbnail.dart';
import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/core/text/format_duration.dart';
import 'package:linglun/core/tracks_repo/album_info.dart';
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
          leading: ClipOval(
            child: CoverThumbnail(track: album.tracks.first, size: 46),
          ),
          title: Text(
            album.title,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          subtitle: Text(
            album.artist ?? '未知艺术家',
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.onSecondaryContainer,
              overflow: TextOverflow.ellipsis,
            ),
            maxLines: 1,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (context.layout != WindowLayout.phone)
                Text(formatDuration(album.durationMs)),
              SizedBox(
                width: 56,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${album.tracks.length > 999 ? '999+' : album.tracks.length} 首',
                  ),
                ),
              ),
            ],
          ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AlbumPage(album: album)),
          ),
        );
      }),
    );
  }
}
