import 'package:flutter_taglib/flutter_taglib.dart';
import 'package:linglun/features/sources/scanner/simple_tag.dart';
import 'package:linglun/features/sources/scanner/utils/artist_splitter.dart';

// TODO: [clean] dynamic 丢掉了类型检查 → TagLibFile。
String? _readAlbumArtist(dynamic file) {
  for (final entry in file.properties.entries) {
    if (entry.key.toUpperCase() == 'ALBUMARTIST' && entry.value.isNotEmpty) {
      final first = entry.value.first?.trim();
      if (first != null && first.isNotEmpty) {
        return first;
      }
    }
  }
  return null;
}

Future<SimpleTag> readSimpleTag(String uri) async {
  final file = await TagLibFile.openAsync(uri);
  if (file == null) {
    // TODO: [clean] 抛的是字符串，用 Exception/自定义异常（lint:
    //   only_throw_errors）。
    throw 'failed to open file';
  }

  // TODO: [bug] 在 try 之外：万一抛异常，file 不会 close。把它挪进 try。
  final artists = splitArtists(file.artist);
  SimpleTag? tag;
  try {
    tag = SimpleTag(
      title: file.title.isEmpty ? null : file.title,
      artists: artists,
      album: file.album.isEmpty ? null : file.album,
      // 如果专辑字段空，直接丢弃专辑艺术家；
      // 否则使用文件内专辑艺术家标签，若无则使用首位艺术家。
      albumArtist: file.album.isEmpty
          ? null
          // FIXME: [design] 没有 ALBUMARTIST 标签时回退到“首位艺术家”。
          //   albumKey = 专辑名\0专辑艺术家，所以没有该标签的合辑/每首艺术家
          //   不同的专辑会被拆成 N 个只有 1 首歌的“专辑”；同一专辑里个别曲目
          //   首位艺术家写法不同（feat.）也会分裂。这是很常见的真实曲库问题（
          //   也影响 Q1：first 安全，但专辑会碎）。回退为空，或回退时按“同目
          //   录+同专辑名”归并。
          : (_readAlbumArtist(file) ?? artists.firstOrNull),
      durationMs: file.duration.inMilliseconds,
    );
  } finally {
    file.close();
  }

  return tag;
}
