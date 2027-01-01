import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/core/processor/search/keyword_notifier.dart';
import 'package:linglun/core/processor/search/search_field.dart';
import 'package:linglun/core/processor/sort/sort_notifier.dart';
import 'package:linglun/core/processor/sort/sort_option.dart';
import 'package:linglun/core/processor/sort/sort_state.dart';
import 'package:linglun/core/widgets/sort_button.dart';
import 'package:material_ui/material_ui.dart';

/// AppBar 右侧的列表操作区：排序菜单、多选按钮、可展开的搜索框。
/// 搜索框获得焦点或有文字时展开；窄屏展开时其他按钮折叠让位。
/// 三者由同一个动画进度 progress（0~1）统一驱动。
class ListActions<E, T extends SortOption<E>> extends ConsumerStatefulWidget {
  final List<Widget> otherActions;
  final NotifierProvider<SortNotifier<E, T>, SortState<E, T>> sortProvider;
  final NotifierProvider<KeywordNotifier, String> keywordProvider;

  const new({
    super.key,
    this.otherActions = const [],
    required this.sortProvider,
    required this.keywordProvider,
  });

  @override
  ConsumerState<ListActions<E, T>> createState() => _ListActionsState<E, T>();
}

class _ListActionsState<E, T extends SortOption<E>>
    extends
        // 若此处漏写泛型，widget 会退化为 raw type，导致 widget.sortProvider
        // 推断为 NotifierProvider<SortNotifier<dynamic, SortOption<dynamic>>, SortState<dynamic, SortOption<dynamic>>>，
        // 丢失 E 和 T 的具体类型，从而使 ref.watch(widget.sortProvider) 无法推导为 SortState<E, T>。
        ConsumerState<ListActions<E, T>> {
  late TextEditingController searchBarController;
  late FocusNode searchBarFocusNode;
  final double searchBarPadding = 8;
  bool isSearchBarExtended = false;

  // 展开条件：有焦点，或已输入文字（有文字时即使失焦也保持展开，
  // 提示"当前列表正在被过滤"）。
  void updateExtendedState() {
    final extended =
        searchBarFocusNode.hasFocus || searchBarController.text.isNotEmpty;
    // 状态变化才重建
    if (isSearchBarExtended != extended) {
      setState(() => isSearchBarExtended = extended);
    }
  }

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
            for (final w in widget.otherActions)
              _Collapsible(progress: progress, child: w),
            _Collapsible(
              progress: progress,
              child: SortButton<E, T>(
                sortState: ref.watch(widget.sortProvider),
                setSort: ref.read(widget.sortProvider.notifier).setSort,
              ),
            ),
            SearchField(
              controller: searchBarController,
              focusNode: searchBarFocusNode,
              keyword: ref.watch(widget.keywordProvider),
              onChanged: ref.read(widget.keywordProvider.notifier).set,
              searchBarPadding: searchBarPadding,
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
