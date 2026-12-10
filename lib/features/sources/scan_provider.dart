import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/tracks_repo/tracks_provider.dart';
import 'package:linglun/features/sources/scanner/events/discover_event.dart';
import 'package:linglun/features/sources/scanner/events/parse_event.dart';
import 'package:linglun/features/sources/scan_state.dart';
import 'package:linglun/features/sources/scanner/scanner.dart';
import 'package:linglun/features/sources/scanner/utils/platforms/platform_scanner_utils.dart';

/// 一次扫描的进度。autoDispose：扫描弹窗关闭（没人监听了）后自动销毁，
/// 而 startScan 在每个事件处检查 ref.mounted——这就是"取消"的实现方式。
/// 注意取消是在"下一个事件到来时"才生效，不是立即停止
/// （discover 卡在某个慢目录时不会马上停）。
class _ScanNotifier extends Notifier<ScanState> {
  bool _running = false;

  @override
  ScanState build() {
    return ScanState();
  }

  Future<void> startScan(Set<String> urisToDiscover) async {
    if (_running) return; // 已经在扫描，忽略重复调用
    _running = true;

    try {
      final existing = await ref.read(tracksProvider.future);

      final trackScanner = Scanner();

      final scannerUtils = createPlatformScannerUtils();

      // 两阶段接力：先把发现阶段跑完，再把发现的文件交给解析阶段。
      final discoverStream = trackScanner.discover(
        scannerUtils,
        urisToDiscover,
      );
      await for (final event in discoverStream) {
        if (!ref.mounted) break;
        state = state.applyDiscover(event);
      }

      if (!ref.mounted) return;
      // TODO: [clean] 上面刚检查过 !ref.mounted 就 return，中间没有 await，下
      //   面的 `if (ref.mounted)` 恒为真 → `final tracksToParse =
      //   state.discoverResult;`。
      var tracksToParse = <FileDiscovered>[];
      if (ref.mounted) {
        tracksToParse = state.discoverResult;
      }

      final parseStream = trackScanner.parse(
        scannerUtils,
        tracksToParse,
        existing,
      );
      await for (final ParseEvent event in parseStream) {
        if (!ref.mounted) break;
        state = state.applyParse(event);
      }
    } finally {
      _running = false; // 正常结束、被取消、抛异常时复位
    }
  }

  Future<void> commitToRepo() async {
    await ref
        .read(tracksRepoProvider)
        .update(
          parsed: state.parseUpdates.map((e) => e.track).toList(),
          skipped: Map.fromEntries(
            state.parseSkips.map((e) => MapEntry(e.sourceKey, e.uri)),
          ),
          missed: state.parseMissings.map((e) => e.sourceKey).toList(),
        );
  }
}

// 注意 autoDispose：同一时间只应有一个扫描弹窗在监听它。
final scanProvider = NotifierProvider.autoDispose<_ScanNotifier, ScanState>(
  _ScanNotifier.new,
);
