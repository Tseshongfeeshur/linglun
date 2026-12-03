import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/features/library/processer/search/library_keyword_provider.dart';
import 'package:material_ui/material_ui.dart';

/// 搜索框：收起时只是一个搜索图标按钮，展开时露出输入框和清除按钮。
class SearchField extends ConsumerStatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final double searchBarPadding;
  final bool extended;
  final double progress;

  const new({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.searchBarPadding,
    required this.extended,
    required this.progress,
  });

  @override
  ConsumerState<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends ConsumerState<SearchField> {
  final _groupId = Object();

  final _iconKey = GlobalKey();
  double _iconWidth = 48; // 首帧的估计值，量到真实值后替换

  // 防抖
  Timer? _debounce;

  void _measureIcon() {
    final w = _iconKey.currentContext?.size?.width;
    if (mounted && w != null && w != _iconWidth) setState(() => _iconWidth = w);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureIcon());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fieldWidth = context.layout == WindowLayout.phone
        ? MediaQuery.sizeOf(context).width -
              widget.searchBarPadding * 2 -
              _iconWidth
        : 240.0;

    // TapRegion 的 groupId 与 TextField 相同，所以点击搜索框内部（含图标、清除按钮）
    // 不算"点击外部"；点击外部则失焦（文本为空时随之收起）。
    return TapRegion(
      groupId: _groupId,
      child: Container(
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainer
              .withAlpha((255 * widget.progress).toInt().clamp(0, 255)),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min, // 收起时宽度 = 一个按钮
          children: [
            IconButton(
              key: _iconKey,
              onPressed: () => widget.focusNode.requestFocus(),
              icon: const Icon(Icons.search),
            ),
            ClipRect(
              child: Align(
                heightFactor: 1,
                alignment: Alignment.centerLeft,
                widthFactor: widget.progress, // 0 → 1：这一段宽度从 0 长到 fieldWidth
                child: SizedBox(
                  width: fieldWidth,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          groupId: _groupId,
                          controller: widget.controller,
                          focusNode: widget.focusNode,
                          onTapOutside: (_) => widget.focusNode.unfocus(),
                          onChanged: (value) {
                            // 防抖
                            _debounce?.cancel();
                            _debounce = Timer(250.ms, () {
                              final keyword = ref.read(libraryKeywordProvider);

                              if (value != keyword) {
                                ref
                                    .read(libraryKeywordProvider.notifier)
                                    .onChanged(value);
                              }
                            });
                          },
                          decoration: InputDecoration(
                            hintText: '搜索',
                            hintStyle: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface
                                  .withAlpha((160 * widget.progress).toInt()),
                              fontSize: 16,
                              overflow: TextOverflow.ellipsis,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ),
                      Opacity(
                        // 清除按钮只在动画后半段（progress 0.5→1）淡入；前半段不响应点击。
                        opacity: ((widget.progress - 0.5) / 0.5).clamp(0, 1),
                        child: IgnorePointer(
                          ignoring: widget.progress < 0.5,
                          child: IconButton(
                            onPressed: () {
                              if (widget.controller.text.isEmpty) {
                                widget.focusNode.unfocus();
                              } else {
                                widget.controller.clear();
                                _debounce?.cancel();
                                // 无视防抖立即提交
                                ref
                                    .read(libraryKeywordProvider.notifier)
                                    .onChanged('');
                                widget.focusNode.requestFocus();
                              }
                            },
                            icon: const Icon(Icons.clear),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
