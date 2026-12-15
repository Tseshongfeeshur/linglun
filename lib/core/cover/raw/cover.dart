import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/cover/empty_cover.dart';
import 'package:linglun/core/cover/raw/cover_provider.dart';
import 'package:linglun/core/tracks_repo/track_info.dart';
import 'package:material_ui/material_ui.dart';

class Cover extends ConsumerWidget {
  final TrackInfo track;
  const new({super.key, required this.track});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cover = ref.watch(coverProvider(track.uri));

    return LayoutBuilder(
      builder: (context, constraints) => AspectRatio(
        aspectRatio: 1,
        child: cover.when(
          data: (data) => data == null
              ? EmptyCover(removed: track.removed)
              : Image.memory(
                  data,
                  // 要先判断宽度有界，否则万一无界会抛异常
                  cacheWidth: constraints.hasBoundedWidth
                      ? (constraints.maxWidth *
                                MediaQuery.devicePixelRatioOf(context))
                            .round()
                      : null,
                  frameBuilder: (context, child, frame, sync) {
                    if (sync) return child;
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        EmptyCover(removed: track.removed, loading: true),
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
                      EmptyCover(removed: track.removed),
                  fit: BoxFit.cover,
                ),
          error: (error, stack) {
            debugPrintStack(stackTrace: stack, label: error.toString());
            return EmptyCover(removed: track.removed);
          },
          loading: () => EmptyCover(removed: track.removed, loading: true),
        ),
      ),
    );
  }
}
