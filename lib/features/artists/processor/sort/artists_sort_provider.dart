import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/processor/sort/sort_notifier.dart';
import 'package:linglun/core/processor/sort/sort_state.dart';
import 'package:linglun/core/repositories/tracks_repo/models/artist_info.dart';
import 'package:linglun/features/artists/processor/sort/sort_artists.dart';

final artistsSortProvider =
    NotifierProvider<
      SortNotifier<ArtistInfo, ArtistsSort>,
      SortState<ArtistInfo, ArtistsSort>
    >(
      () => SortNotifier<ArtistInfo, ArtistsSort>(
        // 默认按姓名升序。
        initial: const SortState<ArtistInfo, ArtistsSort>(
          values: ArtistsSort.values,
          method: ArtistsSort.name,
          descending: false,
        ),
      ),
    );
