import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/features/library/widgets/tracks_actions/check_button.dart';
import 'package:linglun/features/library/widgets/tracks_actions/search_field.dart';
import 'package:linglun/features/library/widgets/tracks_actions/sort_button.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_animate/flutter_animate.dart';

import 'package:linglun/features/library/process_tracks/sort_tracks.dart';

/// AppBar 右侧的列表操作区：排序菜单、多选按钮、可展开的搜索框。
/// 搜索框获得焦点或有文字时展开；窄屏展开时其他按钮折叠让位。
/// 三者由同一个动画进度 progress（0~1）统一驱动。
class TracksActions extends StatefulWidget {
  final SortConfig sortConfig;
  final ValueChanged<SortConfig> onSortChanged;
  const new({super.key, required this.sortConfig, required this.onSortChanged});

  @override
  State<TracksActions> createState() => _TracksActionsState();
}

class _TracksActionsState extends State<TracksActions> {
  // TODO: 搜索文本目前只用来控制"展开/收起"，没有回传给页面做过滤
  // （待办：搜索接入过滤逻辑）。接入时通过回调把 controller.text 传出去，
  // 数据量大时考虑防抖。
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
              child: SortButton(
                sortConfig: widget.sortConfig,
                onSortChanged: widget.onSortChanged,
              ),
            ),
            _Collapsible(progress: progress, child: const CheckButton()),
            SearchField(
              controller: searchBarController,
              focusNode: searchBarFocusNode,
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
