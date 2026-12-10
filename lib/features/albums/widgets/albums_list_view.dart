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
              // TODO: [design] M3 颜色角色用错：onSecondaryContainer 是放在
              //   secondaryContainer 底色上的文字色；surface 上的次要文字应用
              //   onSurfaceVariant。tracks 列表和 album_page 里同样。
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
                // TODO: [clean] 魔法数字（给“999+ 首”留的宽度），artists 页没
                //   有这个固定宽度，两页列表对不齐；统一。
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
          // TODO: [design] 直接传整个 AlbumInfo（见 album_info.dart）。另外在
          //   Frame 内部 push 会整页覆盖抽屉（桌面端常驻的抽屉也会消失），接
          //   go_router 时改成 ShellRoute/嵌套导航。
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AlbumPage(album: album)),
          ),
        );
      }),
    );
  }
}
