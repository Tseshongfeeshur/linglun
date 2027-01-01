import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/repositories/tracks_repo/models/track_info.dart';
import 'package:linglun/core/widgets/cover/empty_cover.dart';
import 'package:linglun/core/widgets/cover/raw/cover_provider.dart';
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
              ? const EmptyCover()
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
                    final loaded = sync || frame != null;
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        const EmptyCover(loading: true),
                        AnimatedOpacity(
                          opacity: loaded ? 1.0 : 0.0,
                          duration: 500.ms,
                          curve: Curves.easeInOutCubic,
                          child: child,
                        ),
                      ],
                    );
                  },
                  errorBuilder: (context, error, stackTrace) =>
                      const EmptyCover(),
                  fit: BoxFit.cover,
                ),
          error: (error, stack) {
            debugPrintStack(stackTrace: stack, label: error.toString());
            return const EmptyCover();
          },
          loading: () => const EmptyCover(loading: true),
        ),
      ),
    );
  }
}
