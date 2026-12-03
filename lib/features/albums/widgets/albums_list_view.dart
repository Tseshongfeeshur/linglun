import 'package:linglun/features/albums/album_info.dart';
import 'package:material_ui/material_ui.dart';

class AlbumsListView extends StatelessWidget {
  final List<AlbumInfo> processedAlbums;
  const new({super.key, required this.processedAlbums});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: processedAlbums.length,
      itemBuilder: ((context, index) =>
          ListTile(title: Text(processedAlbums[index].title))),
    );
  }
}
