import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/cover/raw/cover.dart';
import 'package:linglun/core/cover/thumbnail/cover_thumbnail.dart';
import 'package:linglun/core/text/format_duration.dart';
import 'package:linglun/core/tracks_repo/album_info.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';
import 'package:material_ui/material_ui.dart';

class AlbumPage extends ConsumerWidget {
  final AlbumInfo album;
  const new({super.key, required this.album});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('专辑详情')),
      body: ListView(
        children: [
          // TODO: 响应式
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
          ...album.tracks.map((track) => _TrackListItem(track: track)),
        ],
      ),
    );
  }
}

class _TrackListItem extends ConsumerWidget {
  const new({required this.track});

  final TrackInfo track;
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
