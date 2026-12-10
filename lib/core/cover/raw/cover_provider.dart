import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_taglib/flutter_taglib.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';

// FIXME: [bug] family 的 key 是 TrackInfo，它没重写 ==/hashCode，按对象身份比
//   较。曲库每次重新加载（扫描、删除、将来每次 playCount+1）都会产生全新的
//   TrackInfo 实例 → provider 失效 → 整张原图从文件重新读。key 改成 String（
//   uri 或 albumKey）。
final coverProvider = FutureProvider.autoDispose.family<Uint8List?, TrackInfo>(
  ((ref, track) async {
    TagLibFile? file;
    Uint8List? result;
    try {
      file = await TagLibFile.openAsync(track.uri);
      if (file == null || !file.hasCover) return null;

      result = file.coverData;
    } finally {
      file?.close();
    }
    return result;
  }),
);
