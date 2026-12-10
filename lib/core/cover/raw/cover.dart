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
        error: (e, _) {
          showSnackBar(context, Icons.error, e.toString());
          return const EmptyCover();
        },
        loading: () => const EmptyCover(loading: true),
      ),
    );
  }
}
