import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/core/processor/search/search_field.dart';
import 'package:linglun/core/processor/sort/sort_button.dart';
import 'package:linglun/features/artists/processor/search/artists_keyword_provider.dart';
import 'package:linglun/features/artists/processor/sort/artists_sort_provider.dart';
import 'package:linglun/features/artists/processor/sort/sort_artists.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_animate/flutter_animate.dart';

/// AppBar 右侧的列表操作区：排序菜单、多选按钮、可展开的搜索框。
/// 搜索框获得焦点或有文字时展开；窄屏展开时其他按钮折叠让位。
/// 三者由同一个动画进度 progress（0~1）统一驱动。
// TODO: [dup] 与 albums_actions.dart 只差 provider 名，tracks_actions.dart 只
//   多一个 SelectButton，每份约 100 行。第三份已经出现，该抽了：ListActions<T
//   extends SortOption>(sortProvider, keywordProvider, extraActions)。
class ArtistsActions extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ArtistsActions> createState() => _ArtistsActionsState();
}

class _ArtistsActionsState extends ConsumerState<ArtistsActions> {
  late TextEditingController searchBarController;
  late FocusNode searchBarFocusNode;
  final double searchBarPadding = 8;
  bool isSearchBarExtended = false;

  // 展开条件：有焦点，或已输入文字（有文字时即使失焦也保持展开，
  // 提示"当前列表正在被过滤"）。
  // TODO: [perf] 控制器每次文本/选区变化都会触发它，每次都 setState 重建整个
  //   Animate；只在 isSearchBarExtended 的值真的变了才 setState。
  void updateExtendedState() => setState(
    () => isSearchBarExtended =
        searchBarFocusNode.hasFocus || searchBarController.text.isNotEmpty,
  );

  @override
  void initState() {
    super.initState();
    searchBarController = TextEditingController();
    searchBarController.addListener(updateExtendedState);
    searchBarFocusNode = FocusNode();
    searchBarFocusNode.addListener(updateExtendedState);
  }

  @override
  void dispose() {
    searchBarFocusNode.removeListener(updateExtendedState);
    searchBarFocusNode.dispose();
    searchBarController.removeListener(updateExtendedState);
    searchBarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sortState = ref.watch(artistsSortProvider);

    return Animate(target: isSearchBarExtended ? 1 : 0).custom(
      duration: 200.ms,
      curve: Curves.easeInOutCubic,
      builder: (context, progress, child) => Padding(
        padding: EdgeInsets.symmetric(
          horizontal: (searchBarPadding * progress).clamp(0, searchBarPadding),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _Collapsible(
              progress: progress,
              child: SortButton<ArtistsSort>(
                values: ArtistsSort.values,
                sortState: sortState,
                setSort: ref.read(artistsSortProvider.notifier).setSort,
              ),
            ),
            SearchField(
              controller: searchBarController,
              focusNode: searchBarFocusNode,
              keyword: ref.watch(artistsKeywordProvider),
              onChanged: ref.read(artistsKeywordProvider.notifier).onChanged,
              searchBarPadding: searchBarPadding,
              extended: isSearchBarExtended,
              progress: progress,
            ),
          ],
        ),
      ),
    );
  }
}

/// 窄屏时随搜索框展开而收起的按钮（宽度→0 + 渐隐 + 不再响应点击）；宽屏始终显示。
class _Collapsible extends StatelessWidget {
  final Widget child;
  final double progress;

  const new({required this.child, required this.progress});

  @override
  Widget build(BuildContext context) {
    final visible = context.layout != WindowLayout.phone
        ? 1.0
        : (1 - progress).clamp(0.0, 1.0);
    return ClipRect(
      child: Align(
        alignment: Alignment.centerLeft,
        widthFactor: visible,
        heightFactor: 1,
        child: Opacity(
          opacity: visible,
          child: IgnorePointer(ignoring: visible < 0.5, child: child),
        ),
      ),
    );
  }
}
