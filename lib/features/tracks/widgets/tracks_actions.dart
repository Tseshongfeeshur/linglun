import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/features/tracks/processor/search/tracks_keyword_provider.dart';
import 'package:linglun/features/tracks/processor/sort/tracks_sort_provider.dart';
import 'package:linglun/features/tracks/processor/sort/sort_tracks.dart';
import 'package:linglun/features/tracks/selector/select_button.dart';
import 'package:linglun/core/processor/search/search_field.dart';
import 'package:linglun/core/processor/sort/sort_button.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_animate/flutter_animate.dart';

/// AppBar 右侧的列表操作区：排序菜单、多选按钮、可展开的搜索框。
/// 搜索框获得焦点或有文字时展开；窄屏展开时其他按钮折叠让位。
/// 三者由同一个动画进度 progress（0~1）统一驱动。
// TODO: [dup] 同 artists_actions.dart。
class TracksActions extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<TracksActions> createState() => _TracksActionsState();
}

class _TracksActionsState extends ConsumerState<TracksActions> {
  late TextEditingController searchBarController;
  late FocusNode searchBarFocusNode;
  final double searchBarPadding = 8;
  bool isSearchBarExtended = false;

  // 展开条件：有焦点，或已输入文字（有文字时即使失焦也保持展开，
  // 提示"当前列表正在被过滤"）。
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
    final sortState = ref.watch(tracksSortProvider);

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
              child: SortButton<TracksSort>(
                values: TracksSort.values,
                sortState: sortState,
                setSort: ref.read(tracksSortProvider.notifier).setSort,
              ),
            ),
            _Collapsible(progress: progress, child: const SelectButton()),
            SearchField(
              controller: searchBarController,
              focusNode: searchBarFocusNode,
              keyword: ref.watch(tracksKeywordProvider),
              onChanged: ref.read(tracksKeywordProvider.notifier).onChanged,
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
