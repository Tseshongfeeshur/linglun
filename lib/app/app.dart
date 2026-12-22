import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linglun/app/router/router_provider.dart';
import 'package:linglun/app/theme/theme_builder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_theme/system_theme.dart';

class App extends ConsumerWidget {
  final SystemAccentColor color;
  const new({super.key, required this.color});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      theme: buildTheme(color.accent, Brightness.light),
      darkTheme: buildTheme(color.accent, Brightness.dark),
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
