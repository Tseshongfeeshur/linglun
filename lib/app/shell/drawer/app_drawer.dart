import 'package:linglun/app/shell/drawer/drawer_destination.dart';
import 'package:linglun/core/layout/window_layout.dart';
import 'package:material_ui/material_ui.dart';

import 'package:linglun/core/widgets/reveal_icon.dart';

final List<DrawerDestination> _items = [
  DrawerDestination(
    name: 'tracks',
    title: '曲库',
    icon: Icons.library_music_outlined,
    selectedIcon: Icons.library_music,
  ),
  DrawerDestination(
    name: 'albums',
    title: '专辑',
    icon: Icons.album_outlined,
    selectedIcon: Icons.album,
  ),
  DrawerDestination(
    name: 'artists',
    title: '艺术家',
    icon: Icons.person_outline,
    selectedIcon: Icons.person,
  ),
  DrawerDestination(
    name: 'playlists',
    title: '歌单',
    icon: Icons.queue_music_outlined,
    selectedIcon: Icons.queue_music,
  ),
  DrawerDestination(
    name: 'sources',
    title: '歌曲来源',
    icon: Icons.folder_special_outlined,
    selectedIcon: Icons.folder_special,
  ),
  DrawerDestination(
    name: 'settings',
    title: '设置',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
  ),
];

/// 侧边抽屉。宽度、阴影、圆角都由布局和动画进度 animationProgress 决定
/// （进度由 Frame 的动画给出）。
class AppDrawer extends StatelessWidget {
  final int currentIndex;
  final WindowLayout layout;
  final double mediumDrawerWidth;
  final double largeDrawerWidth;
  final bool extended;
  final double animationProgress;
  // 无参调用表示"切换"，传 true/false 表示指定目标。
  final void Function([bool?]) onSwitch;
  final void Function(int) onSelect;

  const new({
    super.key,
    required this.currentIndex,
    required this.layout,
    required this.mediumDrawerWidth,
    required this.largeDrawerWidth,
    required this.extended,
    required this.animationProgress,
    required this.onSwitch,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        // 阴影只在平板布局出现（展开的抽屉浮在页面之上，随动画进度淡入）；
        // 圆角只在手机布局出现。桌面的抽屉会推开页面，不需要这两样。
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(
              (48 * (layout == WindowLayout.tablet ? animationProgress : 0))
                  .toInt()
                  .clamp(0, 48),
            ),
            blurRadius: 6,
            spreadRadius: 2,
          ),
        ],
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(layout == WindowLayout.phone ? 16 : 0),
          bottomRight: Radius.circular(layout == WindowLayout.phone ? 16 : 0),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      width: layout == WindowLayout.phone
          ? largeDrawerWidth
          : mediumDrawerWidth +
                (largeDrawerWidth - mediumDrawerWidth) * animationProgress,
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainer,
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  height: 56,
                  width: 56,
                  child: Center(
                    child: IconButton(
                      onPressed: () => onSwitch(),
                      icon: RevealIcon(
                        isFilled: extended,
                        outlineIcon: Icons.menu,
                        filledIcon: Icons.menu_open,
                        outlineIconColor: Theme.of(context)
                            .colorScheme
                            .onSurfaceVariant,
                        filledIconColor: Theme.of(context)
                            .colorScheme
                            .onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  children: List.generate(_items.length, (i) {
                    final currentPage = _items[i];
                    final isSelected = currentIndex == i;
                    return ListTile(
                      leading: RevealIcon(
                        isFilled: isSelected,
                        outlineIcon: currentPage.icon,
                        filledIcon: currentPage.selectedIcon,
                      ),
                      title: Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Text(
                          currentPage.title,
                          overflow: TextOverflow.clip,
                          maxLines: 1,
                        ),
                      ),
                      onTap: () {
                        // 非桌面布局下，选了页面后自动收起抽屉。
                        if (layout != WindowLayout.desktop) onSwitch(false);
                        onSelect(i);
                      },
                      selected: isSelected,
                      selectedTileColor: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHigh,
                      contentPadding: const EdgeInsets.only(left: 16),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
