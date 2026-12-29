import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/cover/raw/cover.dart';
import 'package:linglun/core/cover/thumbnail/cover_thumbnail.dart';
import 'package:linglun/core/text/duration_formatting.dart';
import 'package:linglun/core/text/format_track_count.dart';
import 'package:linglun/core/tracks_repo/models/track_info.dart';
import 'package:linglun/core/widgets/artists_text.dart';
import 'package:linglun/features/albums/processor/processed_albums_provider.dart';
import 'package:material_ui/material_ui.dart';

class AlbumPage extends ConsumerWidget {
  final String albumKey;
  const new({super.key, required this.albumKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(title: const Text('专辑详情')),
      body: albums.when(
        data: (data) {
          // TODO: 容错
          final album = data.firstWhere((i) => i.albumKey == albumKey);
          final tracks = List.from(album.tracks)
            ..sort((a, b) {
              if (a.discNumber != null &&
                  b.discNumber != null &&
                  a.discNumber != b.discNumber) {
                return a.discNumber!.compareTo(b.discNumber!);
              }
              if (a.trackNumber != null &&
                  b.trackNumber != null &&
                  a.trackNumber != b.trackNumber) {
                return a.trackNumber!.compareTo(b.trackNumber!);
              }
              return 0;
            });

          return ListView(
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
                    ArtistsText(
                      artists: [if (album.artist != null) album.artist!],
                      removed: false,
                    ),
                  ],
                ),
              ),
              // TODO: ListView(children:) 一次性构建所有曲目，专辑小没问题，规范写法
              //   是 ListView.builder / Sliver。
              ...tracks.map((track) => _TrackListItem(track: track)),
            ],
          );
        },
        error: (error, stack) {
          debugPrintStack(stackTrace: stack, label: error.toString());
          return const Center();
        },
        loading: () => const Center(child: CircularProgressIndicator()),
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
      leading: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 30,
            child: Text(
              formatCount(track.trackNumber ?? 0, 99),
              style: const TextStyle(fontSize: 14),
            ),
          ),
          SizedBox(
            width: coverSize,
            height: coverSize,
            child: CoverThumbnail(
              track: track,
              size: coverSize,
              circular: true,
            ),
          ),
        ],
      ),
      title: Text(
        track.title,
        maxLines: 1,
        style: const TextStyle(overflow: TextOverflow.ellipsis),
      ),
      subtitle: ArtistsText(artists: track.artists, removed: track.removed),
      trailing: Text(track.duration.toClockString()),
    );
  }
}
