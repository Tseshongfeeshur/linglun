import 'package:linglun/core/cover/thumbnail/cover_thumbnail.dart';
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
          leading: ClipOval(
            child: CoverThumbnail(track: artist.tracks.first, size: 46),
          ),
          title: Text(
            artist.name,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          trailing: Text(
            '${artist.tracks.length > 999 ? '999+' : artist.tracks.length} 首',
          ),
        );
      }),
    );
  }
}
