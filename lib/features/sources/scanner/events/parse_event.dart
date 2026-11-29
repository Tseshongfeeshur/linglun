import 'package:linglun/core/tracks_repo/new_track_info.dart';
import 'package:linglun/features/sources/scanner/events/discover_event.dart';

// ===== 解析阶段（读标签，较慢）的事件 =====
sealed class ParseEvent {}

/// 新增或已变化的曲目（也用于"库里有、这次没发现"的曲目，此时 removed == true）。
class TrackParsed extends ParseEvent {
  final NewTrackInfo track;

  new({required this.track});
}

/// 与库里记录一致、无需重新解析的曲目（沿用旧记录）。
class TrackSkipped extends ParseEvent {
  /// 曲目的"身份"，用来在多次扫描之间认出同一个文件：
  /// Linux 为绝对路径；Android 为 SAF 的 document id（与通过哪个目录授权无关）。
  /// 注意它和 uri 不是一回事——uri 可能因授权方式不同而变化。
  final String sourceKey;

  /// 读取/播放用的地址：Linux 是文件路径，Android 是 content:// URI。
  final String uri;
  final String fileName;

  new({required this.sourceKey, required this.uri, required this.fileName});
}

/// 被移除的曲目。
class TrackMissed extends ParseEvent {
  /// 曲目的"身份"，用来在多次扫描之间认出同一个文件：
  /// Linux 为绝对路径；Android 为 SAF 的 document id（与通过哪个目录授权无关）。
  /// 注意它和 uri 不是一回事——uri 可能因授权方式不同而变化。
  final String sourceKey;
  final String fileName;

  new({required this.sourceKey, required this.fileName});
}

class TrackParsedError extends ParseEvent {
  final FileDiscovered file;
  final String detail;
  new({required this.file, required this.detail});
}

class TrackParsedFinish extends ParseEvent {}
