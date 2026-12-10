import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';

const keyColors = FlexKeyColors(
  useKeyColors: true, // 种子生成
  useSecondary: false, // 关闭双种子，由主种子推导
  useTertiary: false, // 关闭三种子，由主种子推导
);

// 根据强调色构造主题
ThemeData buildLightTheme(Color seed) {
  return FlexThemeData.light(
    colors: FlexSchemeColor(primary: seed, secondary: seed),
    keyColors: keyColors,
    tones: FlexTones.material(Brightness.light),
    useMaterial3: true,
    subThemesData: const FlexSubThemesData(
      interactionEffects: true,
      useMaterial3Typography: true,
    ),
    splashFactory: InkSparkle.splashFactory,
  );
}

// TODO: [dup] 明暗两个函数只差 light/dark 与 Brightness → `_buildTheme(seed,
//   brightness)`。
ThemeData buildDarkTheme(Color seed) {
  return FlexThemeData.dark(
    colors: FlexSchemeColor(primary: seed, secondary: seed),
    keyColors: keyColors,
    tones: FlexTones.material(Brightness.dark),
    useMaterial3: true,
    subThemesData: const FlexSubThemesData(
      interactionEffects: true,
      useMaterial3Typography: true,
    ),
    splashFactory: InkSparkle.splashFactory,
  );
}
