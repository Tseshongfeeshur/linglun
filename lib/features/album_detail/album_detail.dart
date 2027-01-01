import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:linglun/core/repositories/tracks_repo/models/album_info.dart';
import 'package:linglun/core/repositories/tracks_repo/models/track_info.dart';
import 'package:linglun/core/text/duration_formatting.dart';
import 'package:linglun/core/text/format_track_count.dart';
import 'package:linglun/core/widgets/artists_text.dart';
import 'package:linglun/core/widgets/cover/raw/cover.dart';
import 'package:linglun/core/widgets/show_snack_bar.dart';
import 'package:linglun/features/albums/processor/processed_albums_provider.dart';
import 'package:material_ui/material_ui.dart';

class AlbumDetail extends ConsumerWidget {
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
          return _AlbumDetailContent(album: album);
        },
        error: (error, stack) {
          debugPrintStack(stackTrace: stack, label: error.toString());
          context.pop();
          showSnackBar(context, Icons.error, error.toString());
          return;
        },
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _AlbumDetailContent extends StatelessWidget {
  const new({required this.album});

  final AlbumInfo album;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    const steps = 16;
    const curve = Curves.easeOutCubic; // 想更柔和可试 Curves.easeInOutCubic

    final stops = List<double>.generate(steps + 1, (i) => i / steps);

    final colors = stops
        .map((t) => surface.withValues(alpha: curve.transform(t)))
        .toList();

    // FIXME: [design] 封面取 tracks.first：顺序是数据库读取顺序，且这首
    //   没内嵌封面时整页无封面（别的曲目有也不管）。
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Stack(
                children: [
                  Cover(track: album.tracks.first),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: -1,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: colors,
                          stops: stops,
                        ),
                      ),
                      child: Padding(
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
                              artists: [
                                if (album.artist != null) album.artist!,
                              ],
                              removed: false,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SliverList.builder(
              itemCount: album.tracks.length,
              itemBuilder: (context, index) =>
                  _TrackListItem(track: album.tracks[index]),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackListItem extends StatelessWidget {
  const new({required this.track});

  final TrackInfo track;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: SizedBox(
        width: 24,
        child: OverflowBox(
          alignment: Alignment.centerLeft,
          maxWidth: double.infinity,
          child: Text(
            track.trackNumber == null
                ? '-'
                : formatCount(track.trackNumber!, 99),
            style: const TextStyle(fontSize: 14),
            maxLines: 1,
          ),
        ),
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
