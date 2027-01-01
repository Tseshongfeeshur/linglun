import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:linglun/app/shell/drawer/app_drawer.dart';
import 'package:linglun/core/layout/window_layout.dart';
import 'package:linglun/core/widgets/drawer/drawer_provider.dart';
import 'package:linglun/core/widgets/drawer/drawer_state.dart';
import 'package:material_ui/material_ui.dart';

/// 应用外壳：左侧抽屉 + 页面区。
class AppShell extends ConsumerWidget {
  final StatefulNavigationShell shell;

  const new({super.key, required this.shell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drawerState = ref.watch<DrawerState>(drawerProvider);
    final layout = context.layout;
    // 抽屉两种宽度：收起态 56（只有图标）、展开态 220。
    const double mediumDrawerWidth = 56, largeDrawerWidth = 220;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      // progress 是 0（收起）~ 1（展开）的动画进度。三种布局下抽屉的行为：
      //   phone  ：抽屉(220)从左侧滑入并浮在页面上，页面不让位，背后有半透明遮罩；
      //   tablet ：页面左侧固定留 56 给收起态抽屉；展开时抽屉在页面上方变宽（带阴影），
      //            不推动页面；
      //   desktop：抽屉常驻，页面左边距随动画在 56 ~ 220 之间插值，推动页面。
      body: Animate(target: drawerState.isExpandedAt(layout) ? 1 : 0).custom(
        duration: 200.ms,
        curve: Curves.easeInOutCubic,
        builder: (context, progress, _) => Stack(
          children: [
            Padding(
              padding: EdgeInsets.only(
                left: layout == WindowLayout.phone
                    ? 0
                    : (layout == WindowLayout.tablet
                          ? mediumDrawerWidth
                          : mediumDrawerWidth +
                                (largeDrawerWidth - mediumDrawerWidth) *
                                    progress),
              ),
              child:
                  Animate(
                    target: layout == WindowLayout.desktop ? 1 : 0,
                    child: shell,
                  ).custom(
                    duration: 300.ms,
                    curve: Curves.easeInOutCubic,
                    builder: (context, value, child) => Container(
                      color: Theme.of(context).colorScheme.surfaceContainer,
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: 12 * value,
                          top: 12 * value,
                          bottom: 12 * value,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24 * value),
                          child: shell,
                        ),
                      ),
                    ),
                  ),
            ),
            // 遮罩：只在手机布局下有颜色。它始终在树里，靠 IgnorePointer 决定是否拦截点击：
            // 手机且抽屉展开时才拦截（吸收对页面的点击），点击后由下面抽屉上的
            // TapRegion.onTapOutside 负责把抽屉收起。
            Positioned.fill(
              child: IgnorePointer(
                ignoring:
                    !(layout == WindowLayout.phone &&
                        drawerState.isExpandedAt(layout)),
                child: Container(
                  color: Colors.black.withAlpha(
                    (120 * (layout == WindowLayout.phone ? progress : 0))
                        .toInt()
                        .clamp(0, 120),
                  ),
                ),
              ),
            ),
            Positioned(
              left: layout == WindowLayout.phone
                  ? (-largeDrawerWidth * (1 - progress))
                  : 0,
              top: 0,
              bottom: 0,
              width: layout == WindowLayout.phone
                  ? largeDrawerWidth
                  : mediumDrawerWidth +
                        (largeDrawerWidth - mediumDrawerWidth) * progress,
              // 点击抽屉外部就收起抽屉（桌面端抽屉常驻，所以关掉）。
              child: TapRegion(
                enabled: layout != WindowLayout.desktop,
                onTapOutside: (event) => ref
                    .read(drawerProvider.notifier)
                    .switchExtendingAt(layout, target: false),
                child: AppDrawer(
                  currentIndex: shell.currentIndex,
                  layout: layout,
                  mediumDrawerWidth: mediumDrawerWidth,
                  largeDrawerWidth: largeDrawerWidth,
                  extended: drawerState.isExpandedAt(layout),
                  animationProgress: progress,
                  onSwitch: ([bool? value]) => ref
                      .read(drawerProvider.notifier)
                      .switchExtendingAt(layout, target: value),
                  onSelect: (int index) => shell.goBranch(index),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
