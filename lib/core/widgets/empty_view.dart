import 'package:material_ui/material_ui.dart';

class EmptyView extends StatelessWidget {
  final bool searching;
  final Widget action;
  const new({
    super.key,
    this.searching = false,
    this.action = const Text('列表为空', style: TextStyle(fontSize: 16)),
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 20,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).colorScheme.surfaceContainer,
            ),
            child: searching
                // 搜索状态空图标
                ? Padding(
                    // 平衡视觉
                    padding: const EdgeInsets.only(left: 4),
                    child: Icon(
                      Icons.search_off,
                      size: 64,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  )
                // 非搜索状态空图标
                : Icon(
                    Icons.inbox,
                    size: 64,
                    color: Theme.of(context).colorScheme.outline,
                  ),
          ),
          searching
              ? const Text('无结果', style: TextStyle(fontSize: 16))
              : action,
          const SizedBox(height: 48),
        ],
      ),
    );
  }
}
