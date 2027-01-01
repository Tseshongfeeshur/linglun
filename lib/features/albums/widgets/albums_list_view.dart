import 'package:go_router/go_router.dart';
import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/core/repositories/tracks_repo/models/album_info.dart';
import 'package:linglun/core/text/duration_formatting.dart';
import 'package:linglun/core/text/format_track_count.dart';
import 'package:linglun/core/widgets/artists_text.dart';
import 'package:linglun/core/widgets/cover/thumbnail/cover_thumbnail.dart';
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
                  child: Text('${formatCount(album.tracks.length, 999)} 首'),
                ),
              ),
            ],
          ),
          onTap: () => context.goNamed(
            'album-detail',
            queryParameters: {'albumKey': album.albumKey},
          ),
        );
      }),
    );
  }
}
