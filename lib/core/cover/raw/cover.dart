import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/cover/empty_cover.dart';
import 'package:linglun/core/cover/raw/cover_provider.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';
import 'package:linglun/core/widgets/show_snack_bar.dart';
import 'package:material_ui/material_ui.dart';

class Cover extends ConsumerWidget {
  final TrackInfo track;
  const new({super.key, required this.track});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cover = ref.watch(coverProvider(track));

    return AspectRatio(
      aspectRatio: 1,
      child: cover.when(
        data: (data) => data == null
            ? const EmptyCover()
            // TODO: [perf] 原图字节没设 cacheWidth，几千像素的封面会被完整解
            //   码进内存（几十 MB），页面只显示屏幕宽度。按布局宽度×DPR 设
            //   cacheWidth。
            : Image.memory(
                data,
                frameBuilder: (context, child, frame, sync) {
                  if (sync) return child;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      const EmptyCover(loading: true),
                      child
                          .animate(target: frame != null ? 1 : 0)
                          .fadeIn(
                            duration: 500.ms,
                            curve: Curves.easeInOutCubic,
                          ),
                    ],
                  );
                },
                errorBuilder: (context, error, stackTrace) =>
                    const EmptyCover(),
                fit: BoxFit.cover,
              ),
        // FIXME: [bug] 在 build 里弹 SnackBar（副作用）：build 会被多次调用 →
        //   重复弹；还可能在构建期间触发 ScaffoldMessenger 的 setState 断言。
        //   build 里只显示占位，提示放到 ref.listen 里。
        error: (e, _) {
          showSnackBar(context, Icons.error, e.toString());
          return const EmptyCover();
        },
        loading: () => const EmptyCover(loading: true),
      ),
    );
  }
}
