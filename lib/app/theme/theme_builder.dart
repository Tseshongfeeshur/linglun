import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';

const _keyColors = FlexKeyColors(
  useKeyColors: true, // 种子生成
  useSecondary: false, // 关闭双种子，由主种子推导
  useTertiary: false, // 关闭三种子，由主种子推导
);
const _subThemesData = FlexSubThemesData(
  interactionEffects: true,
  useMaterial3Typography: true,
);
const _splashFactory = InkSparkle.splashFactory;

ThemeData buildTheme(Color seed, Brightness brightness) {
  final colors = FlexSchemeColor(primary: seed, secondary: seed);
  final tones = FlexTones.material(brightness);

  return brightness == Brightness.light
      ? FlexThemeData.light(
          colors: colors,
          keyColors: _keyColors,
          tones: tones,
          subThemesData: _subThemesData,
          splashFactory: _splashFactory,
        )
      : FlexThemeData.dark(
          colors: colors,
          keyColors: _keyColors,
          tones: tones,
          subThemesData: _subThemesData,
          splashFactory: _splashFactory,
        );
}
