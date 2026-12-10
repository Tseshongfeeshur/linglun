import 'package:linglun/core/text/collation.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';

class ArtistInfo {
  final int id;
  final String name;
  final Collation nameCollation;
  final String searchKey;
  final List<TrackInfo> tracks;

  new({
    required this.id,
    required this.name,
    required this.nameCollation,
    required this.searchKey,
    required this.tracks,
  });

  // TODO: [design] addTrack 看似返回新对象，实际 `tracks..add` 原地修改了共用
  //   的同一个 List（旧对象也被改了），而且每个（曲目,艺术家）对都新建一个
  //   ArtistInfo。艺术家页不需要这种“伪不可变”：在 provider 里先用 Map<int,
  //   List<TrackInfo>> 累积，最后一次性构造 ArtistInfo，然后删掉 addTrack。
  ArtistInfo addTrack(TrackInfo track) {
    return ArtistInfo(
      id: id,
      name: name,
      nameCollation: nameCollation,
      searchKey: searchKey,
      tracks: tracks..add(track),
    );
  }
}
