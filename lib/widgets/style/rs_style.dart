import '../../constants/rs_color.dart';
import 'app_fonts.dart';

/// Extension to ensure color.toCss works seamlessly with pure Dart Color
extension ColorCssHelper on Color {
  String get toCss => toHex();
}

class FontWeight {
  final String value;
  const FontWeight(this.value);

  static const w100 = FontWeight('100');
  static const w200 = FontWeight('200');
  static const w300 = FontWeight('300');
  static const normal = FontWeight('400');
  static const w400 = FontWeight('400');
  static const w500 = FontWeight('500');
  static const w600 = FontWeight('600');
  static const bold = FontWeight('700');
  static const w700 = FontWeight('700');
  static const w800 = FontWeight('800');
  static const w900 = FontWeight('900');
}

enum TextAlign { left, right, center, justify, start, end }

class EdgeInsets {
  final String cssValue;
  const EdgeInsets(this.cssValue);

  static const zero = EdgeInsets('0px');

  static EdgeInsets symmetric({double vertical = 0, double horizontal = 0}) {
    return EdgeInsets('${vertical}px ${horizontal}px');
  }

  static EdgeInsets only({
    double left = 0,
    double right = 0,
    double top = 0,
    double bottom = 0,
  }) {
    return EdgeInsets('${top}px ${right}px ${bottom}px ${left}px');
  }

  static EdgeInsets all(double value) {
    return EdgeInsets('${value}px');
  }

  @override
  String toString() => cssValue;
}

// ==========================================
// MONTSERRAT (NEO) STYLES
// ==========================================
enum TStyle {
  f7_B, f7_S, f7_M, f7_T, f7_R, f7_L,
  f8_B, f8_S, f8_M, f8_T, f8_R, f8_L,
  f10_B, f10_S, f10_M, f10_T, f10_R, f10_L,
  f11_B, f11_S, f11_M, f11_T, f11_R, f11_L,
  f12_B, f12_S, f12_M, f12_T, f12_R, f12_L,
  f14_B, f14_S, f14_M, f14_T, f14_R, f14_L,
  f16_B, f16_S, f16_M, f16_T, f16_R, f16_L,
  f18_B, f18_S, f18_M, f18_T, f18_R, f18_L,
  f20_B, f20_S, f20_M, f20_T, f20_R, f20_L,
  f22_R, f24_R, f24_B, f26_R, f28_R,f28_B, f30_R,
  f32_B, f36_B, f40_R, f50_R, f60_B, f64_R
}

extension TextStylesHandler on TStyle {
  String get style {
    return _TextStyles.mobileStylesMap[this]!
        .entries
        .map((e) => '${e.key}: ${e.value}')
        .join('; ') +
        ';';
  }

  String styleWith({
    Color? color,
    String fontFamily = "",
    FontWeight? fontWeight,
    double? fontSize,
    double? lineHeight,
  }) {
    var map = Map<String, String>.from(_TextStyles.mobileStylesMap[this]!);
    if (color != null) map['color'] = color.toCss;
    if (fontFamily.isNotEmpty) map['font-family'] = fontFamily;
    if (fontWeight != null) map['font-weight'] = fontWeight.value;
    if (fontSize != null) map['font-size'] = '${fontSize}px';
    if (lineHeight != null) map['line-height'] = lineHeight.toString();

    return map.entries.map((e) => '${e.key}: ${e.value}').join('; ') + ';';
  }
}

abstract class _TextStyles implements AppFontsNeo {
  static double extraSize = 1.0;

  static Map<String, String> _build(
      String family,
      double size, {
        FontWeight? weight,
        double? height,
      }) {
    var map = <String, String>{
      'font-family': family,
      'font-size': '${size + extraSize}px',
      'color': RSColor.fontColor.toCss,
    };
    if (weight != null) map['font-weight'] = weight.value;
    if (height != null) map['line-height'] = height.toString();
    return map;
  }

  static final Map<TStyle, Map<String, String>> mobileStylesMap = {
    TStyle.f7_S: _build(AppFontsNeo.montserratSemiBold, 7, weight: FontWeight.w600),
    TStyle.f7_B: _build(AppFontsNeo.montserratBold, 7, weight: FontWeight.bold),
    TStyle.f7_L: _build(AppFontsNeo.montserratLight, 7, weight: FontWeight.w300),
    TStyle.f7_T: _build(AppFontsNeo.montserratThin, 7, weight: FontWeight.w100),
    TStyle.f7_R: _build(AppFontsNeo.montserratRegular, 7, weight: FontWeight.normal),
    TStyle.f7_M: _build(AppFontsNeo.montserratMedium, 7, weight: FontWeight.w500),

    TStyle.f8_S: _build(AppFontsNeo.montserratSemiBold, 8, weight: FontWeight.w600),
    TStyle.f8_B: _build(AppFontsNeo.montserratBold, 8, weight: FontWeight.bold),
    TStyle.f8_L: _build(AppFontsNeo.montserratLight, 8, weight: FontWeight.w300),
    TStyle.f8_T: _build(AppFontsNeo.montserratThin, 8, weight: FontWeight.w100),
    TStyle.f8_R: _build(AppFontsNeo.montserratRegular, 8, weight: FontWeight.normal),
    TStyle.f8_M: _build(AppFontsNeo.montserratMedium, 8, weight: FontWeight.w500),

    TStyle.f10_S: _build(AppFontsNeo.montserratSemiBold, 10, weight: FontWeight.w600),
    TStyle.f10_B: _build(AppFontsNeo.montserratBold, 10, weight: FontWeight.bold),
    TStyle.f10_L: _build(AppFontsNeo.montserratLight, 10, weight: FontWeight.w300),
    TStyle.f10_T: _build(AppFontsNeo.montserratThin, 10, weight: FontWeight.w100),
    TStyle.f10_R: _build(AppFontsNeo.montserratRegular, 10, weight: FontWeight.normal),
    TStyle.f10_M: _build(AppFontsNeo.montserratMedium, 10, weight: FontWeight.w500),

    TStyle.f11_S: _build(AppFontsNeo.montserratSemiBold, 11, weight: FontWeight.w600),
    TStyle.f11_B: _build(AppFontsNeo.montserratBold, 11, weight: FontWeight.bold),
    TStyle.f11_L: _build(AppFontsNeo.montserratLight, 11, weight: FontWeight.w300),
    TStyle.f11_T: _build(AppFontsNeo.montserratThin, 11, weight: FontWeight.w100),
    TStyle.f11_R: _build(AppFontsNeo.montserratRegular, 11, weight: FontWeight.normal),
    TStyle.f11_M: _build(AppFontsNeo.montserratMedium, 11, weight: FontWeight.w500),

    TStyle.f12_S: _build(AppFontsNeo.montserratSemiBold, 12, weight: FontWeight.w600),
    TStyle.f12_B: _build(AppFontsNeo.montserratBold, 12, weight: FontWeight.bold),
    TStyle.f12_L: _build(AppFontsNeo.montserratLight, 12, weight: FontWeight.w300),
    TStyle.f12_T: _build(AppFontsNeo.montserratThin, 12, weight: FontWeight.w100),
    TStyle.f12_R: _build(AppFontsNeo.montserratRegular, 12, weight: FontWeight.normal),
    TStyle.f12_M: _build(AppFontsNeo.montserratMedium, 12, weight: FontWeight.w500),

    TStyle.f14_S: _build(AppFontsNeo.montserratSemiBold, 14, weight: FontWeight.w600),
    TStyle.f14_B: _build(AppFontsNeo.montserratBold, 14, weight: FontWeight.bold),
    TStyle.f14_L: _build(AppFontsNeo.montserratLight, 14, weight: FontWeight.w300),
    TStyle.f14_T: _build(AppFontsNeo.montserratThin, 14, weight: FontWeight.w100),
    TStyle.f14_R: _build(AppFontsNeo.montserratRegular, 14, weight: FontWeight.normal),
    TStyle.f14_M: _build(AppFontsNeo.montserratMedium, 14, weight: FontWeight.w500),

    TStyle.f16_S: _build(AppFontsNeo.montserratSemiBold, 16, weight: FontWeight.w600),
    TStyle.f16_B: _build(AppFontsNeo.montserratBold, 16, weight: FontWeight.bold),
    TStyle.f16_L: _build(AppFontsNeo.montserratLight, 16, weight: FontWeight.w300),
    TStyle.f16_T: _build(AppFontsNeo.montserratThin, 16, weight: FontWeight.w100),
    TStyle.f16_R: _build(AppFontsNeo.montserratRegular, 16, weight: FontWeight.normal),
    TStyle.f16_M: _build(AppFontsNeo.montserratMedium, 16, weight: FontWeight.w500),

    TStyle.f18_S: _build(AppFontsNeo.montserratSemiBold, 18, weight: FontWeight.w600),
    TStyle.f18_B: _build(AppFontsNeo.montserratBold, 18, weight: FontWeight.bold),
    TStyle.f18_L: _build(AppFontsNeo.montserratLight, 18, weight: FontWeight.w300),
    TStyle.f18_T: _build(AppFontsNeo.montserratThin, 18, weight: FontWeight.w100),
    TStyle.f18_R: _build(AppFontsNeo.montserratRegular, 18, weight: FontWeight.normal),
    TStyle.f18_M: _build(AppFontsNeo.montserratMedium, 18, weight: FontWeight.w500),

    TStyle.f20_B: _build(AppFontsNeo.montserratBold, 20, weight: FontWeight.bold),
    TStyle.f20_R: _build(AppFontsNeo.montserratRegular, 20, weight: FontWeight.normal),
    TStyle.f20_S: _build(AppFontsNeo.montserratSemiBold, 20, weight: FontWeight.w600),
    TStyle.f20_M: _build(AppFontsNeo.montserratMedium, 20, weight: FontWeight.w500),
    TStyle.f20_T: _build(AppFontsNeo.montserratThin, 20, weight: FontWeight.w100),
    TStyle.f20_L: _build(AppFontsNeo.montserratLight, 20, weight: FontWeight.w300),

    TStyle.f22_R: _build(AppFontsNeo.montserratRegular, 22, weight: FontWeight.normal),
    TStyle.f24_R: _build(AppFontsNeo.montserratRegular, 24, weight: FontWeight.normal),
    TStyle.f24_B: _build(AppFontsNeo.montserratBold, 24, weight: FontWeight.bold),
    TStyle.f26_R: _build(AppFontsNeo.montserratRegular, 26, weight: FontWeight.normal),
    TStyle.f28_R: _build(AppFontsNeo.montserratRegular, 28, weight: FontWeight.normal),
    TStyle.f28_B: _build(AppFontsNeo.montserratBold, 28, weight: FontWeight.bold),
    TStyle.f30_R: _build(AppFontsNeo.montserratRegular, 30, weight: FontWeight.normal),
    TStyle.f32_B: _build(AppFontsNeo.montserratBold, 32, weight: FontWeight.bold),
    TStyle.f36_B: _build(AppFontsNeo.montserratBold, 36, weight: FontWeight.bold),
    TStyle.f40_R: _build(AppFontsNeo.montserratRegular, 40, weight: FontWeight.normal, height: 1.0),
    TStyle.f50_R: _build(AppFontsNeo.montserratRegular, 50, weight: FontWeight.normal, height: 1.0),
    TStyle.f60_B: _build(AppFontsNeo.montserratBold, 60, weight: FontWeight.bold, height: 1.0),
    TStyle.f64_R: _build(AppFontsNeo.montserratBold, 64, weight: FontWeight.bold, height: 1.0),
  };
}

abstract class RSStyle {
  static String rsDecoration({
    Color? fillColor,
    bool isFilled = false,
    bool displayBorder = true,
    double radius = 0.0,
    Color? borderColor,
    Color? focusColor,
  }) {
    fillColor ??= RSColor.white;
    borderColor ??= RSColor.borderSideColor;
    return 'padding: 8px 15px; background-color: ${isFilled ? fillColor.toCss : 'transparent'}; border-radius: ${radius}px; border: ${displayBorder ? '1.2px solid ${borderColor.toCss}' : 'none'}; box-sizing: border-box;';
  }

  static String raisedButtonStyle(Color color) {
    return 'background-color: ${color.toCss}; padding: 12px 16px; border-radius: 10px; border: none; cursor: pointer; color: ${RSColor.white.toCss}; font-family: ${AppFontsNeo.montserratBold}; font-weight: bold; font-size: 17px; display: inline-flex; align-items: center; justify-content: center;';
  }
}

// ==========================================
// PLUS JAKARTA SANS (PJS) STYLES
// ==========================================
enum PjsStyle {
  f7_B, f7_S, f7_M, f7_T, f7_R, f7_L,
  f8_B, f8_S, f8_M, f8_T, f8_R, f8_L,
  f10_B, f10_S, f10_M, f10_T, f10_R, f10_L,
  f11_B, f11_S, f11_M, f11_T, f11_R, f11_L,
  f12_B, f12_S, f12_M, f12_T, f12_R, f12_L,
  f14_B, f14_S, f14_M, f14_T, f14_R, f14_L,
  f16_B, f16_S, f16_M, f16_T, f16_R, f16_L,
  f18_B, f18_S, f18_M, f18_T, f18_R, f18_L,
  f20_B, f20_S, f20_M, f20_T, f20_R, f20_L,
  f22_R, f24_R, f26_R, f28_R, f30_R,
  f40_R, f50_R, f60_B
}

extension PjsTextStylesHandler on PjsStyle {
  String get style =>
      _PjsTextStyles.mobileStylesMap[this]!
          .entries
          .map((e) => '${e.key}: ${e.value}')
          .join('; ') +
          ';';

  String styleWith({
    Color? color,
    String fontFamily = "",
    FontWeight? fontWeight,
    double? fontSize,
    double? lineHeight,
  }) {
    var map = Map<String, String>.from(_PjsTextStyles.mobileStylesMap[this]!);
    if (color != null) map['color'] = color.toCss;
    if (fontFamily.isNotEmpty) map['font-family'] = fontFamily;
    if (fontWeight != null) map['font-weight'] = fontWeight.value;
    if (fontSize != null) map['font-size'] = '${fontSize}px';
    if (lineHeight != null) map['line-height'] = lineHeight.toString();
    return map.entries.map((e) => '${e.key}: ${e.value}').join('; ') + ';';
  }
}

abstract class _PjsTextStyles implements AppFontsPjs {
  static double extraSize = 1.0;

  static Map<String, String> _buildPjs(
      String family,
      double size, {
        FontWeight? weight,
        double? height,
      }) {
    var map = <String, String>{
      'font-family': family,
      'font-size': '${size + extraSize}px',
      'color': RSColor.fontColor.toCss,
    };
    if (weight != null) map['font-weight'] = weight.value;
    if (height != null) map['line-height'] = height.toString();
    return map;
  }

  static final Map<PjsStyle, Map<String, String>> mobileStylesMap = {
    PjsStyle.f7_S: _buildPjs(AppFontsPjs.pjsSemiBold, 7, weight: FontWeight.w600),
    PjsStyle.f7_B: _buildPjs(AppFontsPjs.pjsBold, 7, weight: FontWeight.bold),
    PjsStyle.f7_L: _buildPjs(AppFontsPjs.pjsLight, 7, weight: FontWeight.w300),
    PjsStyle.f7_T: _buildPjs(AppFontsPjs.pjsThin, 7, weight: FontWeight.w100),
    PjsStyle.f7_R: _buildPjs(AppFontsPjs.pjsRegular, 7, weight: FontWeight.normal),
    PjsStyle.f7_M: _buildPjs(AppFontsPjs.pjsMedium, 7, weight: FontWeight.w500),

    PjsStyle.f8_S: _buildPjs(AppFontsPjs.pjsSemiBold, 8, weight: FontWeight.w600),
    PjsStyle.f8_B: _buildPjs(AppFontsPjs.pjsBold, 8, weight: FontWeight.bold),
    PjsStyle.f8_L: _buildPjs(AppFontsPjs.pjsLight, 8, weight: FontWeight.w300),
    PjsStyle.f8_T: _buildPjs(AppFontsPjs.pjsThin, 8, weight: FontWeight.w100),
    PjsStyle.f8_R: _buildPjs(AppFontsPjs.pjsRegular, 8, weight: FontWeight.normal),
    PjsStyle.f8_M: _buildPjs(AppFontsPjs.pjsMedium, 8, weight: FontWeight.w500),

    PjsStyle.f10_S: _buildPjs(AppFontsPjs.pjsSemiBold, 10, weight: FontWeight.w600),
    PjsStyle.f10_B: _buildPjs(AppFontsPjs.pjsBold, 10, weight: FontWeight.bold),
    PjsStyle.f10_L: _buildPjs(AppFontsPjs.pjsLight, 10, weight: FontWeight.w300),
    PjsStyle.f10_T: _buildPjs(AppFontsPjs.pjsThin, 10, weight: FontWeight.w100),
    PjsStyle.f10_R: _buildPjs(AppFontsPjs.pjsRegular, 10, weight: FontWeight.normal),
    PjsStyle.f10_M: _buildPjs(AppFontsPjs.pjsMedium, 10, weight: FontWeight.w500),

    PjsStyle.f11_S: _buildPjs(AppFontsPjs.pjsSemiBold, 11, weight: FontWeight.w600),
    PjsStyle.f11_B: _buildPjs(AppFontsPjs.pjsBold, 11, weight: FontWeight.bold),
    PjsStyle.f11_L: _buildPjs(AppFontsPjs.pjsLight, 11, weight: FontWeight.w300),
    PjsStyle.f11_T: _buildPjs(AppFontsPjs.pjsThin, 11, weight: FontWeight.w100),
    PjsStyle.f11_R: _buildPjs(AppFontsPjs.pjsRegular, 11, weight: FontWeight.normal),
    PjsStyle.f11_M: _buildPjs(AppFontsPjs.pjsMedium, 11, weight: FontWeight.w500),

    PjsStyle.f12_S: _buildPjs(AppFontsPjs.pjsSemiBold, 12, weight: FontWeight.w600),
    PjsStyle.f12_B: _buildPjs(AppFontsPjs.pjsBold, 12, weight: FontWeight.bold),
    PjsStyle.f12_L: _buildPjs(AppFontsPjs.pjsLight, 12, weight: FontWeight.w300),
    PjsStyle.f12_T: _buildPjs(AppFontsPjs.pjsThin, 12, weight: FontWeight.w100),
    PjsStyle.f12_R: _buildPjs(AppFontsPjs.pjsRegular, 12, weight: FontWeight.normal),
    PjsStyle.f12_M: _buildPjs(AppFontsPjs.pjsMedium, 12, weight: FontWeight.w500),

    PjsStyle.f14_S: _buildPjs(AppFontsPjs.pjsSemiBold, 14, weight: FontWeight.w600),
    PjsStyle.f14_B: _buildPjs(AppFontsPjs.pjsBold, 14, weight: FontWeight.bold),
    PjsStyle.f14_L: _buildPjs(AppFontsPjs.pjsLight, 14, weight: FontWeight.w300),
    PjsStyle.f14_T: _buildPjs(AppFontsPjs.pjsThin, 14, weight: FontWeight.w100),
    PjsStyle.f14_R: _buildPjs(AppFontsPjs.pjsRegular, 14, weight: FontWeight.normal),
    PjsStyle.f14_M: _buildPjs(AppFontsPjs.pjsMedium, 14, weight: FontWeight.w500),

    PjsStyle.f16_S: _buildPjs(AppFontsPjs.pjsSemiBold, 16, weight: FontWeight.w600),
    PjsStyle.f16_B: _buildPjs(AppFontsPjs.pjsBold, 16, weight: FontWeight.bold),
    PjsStyle.f16_L: _buildPjs(AppFontsPjs.pjsLight, 16, weight: FontWeight.w300),
    PjsStyle.f16_T: _buildPjs(AppFontsPjs.pjsThin, 16, weight: FontWeight.w100),
    PjsStyle.f16_R: _buildPjs(AppFontsPjs.pjsRegular, 16, weight: FontWeight.normal),
    PjsStyle.f16_M: _buildPjs(AppFontsPjs.pjsMedium, 16, weight: FontWeight.w500),

    PjsStyle.f18_S: _buildPjs(AppFontsPjs.pjsSemiBold, 18, weight: FontWeight.w600),
    PjsStyle.f18_B: _buildPjs(AppFontsPjs.pjsBold, 18, weight: FontWeight.bold),
    PjsStyle.f18_L: _buildPjs(AppFontsPjs.pjsLight, 18, weight: FontWeight.w300),
    PjsStyle.f18_T: _buildPjs(AppFontsPjs.pjsThin, 18, weight: FontWeight.w100),
    PjsStyle.f18_R: _buildPjs(AppFontsPjs.pjsRegular, 18, weight: FontWeight.normal),
    PjsStyle.f18_M: _buildPjs(AppFontsPjs.pjsMedium, 18, weight: FontWeight.w500),

    PjsStyle.f20_B: _buildPjs(AppFontsPjs.pjsBold, 20, weight: FontWeight.bold),
    PjsStyle.f20_R: _buildPjs(AppFontsPjs.pjsRegular, 20, weight: FontWeight.normal),
    PjsStyle.f20_S: _buildPjs(AppFontsPjs.pjsSemiBold, 20, weight: FontWeight.w600),
    PjsStyle.f20_M: _buildPjs(AppFontsPjs.pjsMedium, 20, weight: FontWeight.w500),
    PjsStyle.f20_T: _buildPjs(AppFontsPjs.pjsThin, 20, weight: FontWeight.w100),
    PjsStyle.f20_L: _buildPjs(AppFontsPjs.pjsLight, 20, weight: FontWeight.w300),

    PjsStyle.f22_R: _buildPjs(AppFontsPjs.pjsRegular, 22, weight: FontWeight.normal),
    PjsStyle.f24_R: _buildPjs(AppFontsPjs.pjsRegular, 24, weight: FontWeight.normal),
    PjsStyle.f26_R: _buildPjs(AppFontsPjs.pjsRegular, 26, weight: FontWeight.normal),
    PjsStyle.f28_R: _buildPjs(AppFontsPjs.pjsRegular, 28, weight: FontWeight.normal),
    PjsStyle.f30_R: _buildPjs(AppFontsPjs.pjsRegular, 30, weight: FontWeight.normal),
    PjsStyle.f40_R: _buildPjs(AppFontsPjs.pjsRegular, 40, weight: FontWeight.normal, height: 1.0),
    PjsStyle.f50_R: _buildPjs(AppFontsPjs.pjsRegular, 50, weight: FontWeight.normal, height: 1.0),
    PjsStyle.f60_B: _buildPjs(AppFontsPjs.pjsBold, 60, weight: FontWeight.bold, height: 1.0),
  };
}

// ==========================================
// NUNITO STYLES (NEW - DIGIGYAN UI)
// ==========================================
enum NunitoStyle {
  f7_B, f7_S, f7_M, f7_T, f7_R, f7_L,
  f8_B, f8_S, f8_M, f8_T, f8_R, f8_L,
  f10_B, f10_S, f10_M, f10_T, f10_R, f10_L,
  f11_B, f11_S, f11_M, f11_T, f11_R, f11_L,
  f12_B, f12_S, f12_M, f12_T, f12_R, f12_L,
  f14_B, f14_S, f14_M, f14_T, f14_R, f14_L,
  f16_B, f16_S, f16_M, f16_T, f16_R, f16_L,
  f18_B, f18_S, f18_M, f18_T, f18_R, f18_L,
  f20_B, f20_S, f20_M, f20_T, f20_R, f20_L,
  f22_R, f22_B, f24_R, f24_B, f26_R, f28_R, f28_B, f30_R,
  f32_B, f36_B, f40_R, f50_R, f60_B, f64_R, f64_EB
}

extension NunitoTextStylesHandler on NunitoStyle {
  String get style =>
      _NunitoTextStyles.mobileStylesMap[this]!
          .entries
          .map((e) => '${e.key}: ${e.value}')
          .join('; ') +
          ';';

  String styleWith({
    Color? color,
    String fontFamily = "",
    FontWeight? fontWeight,
    double? fontSize,
    double? lineHeight,
  }) {
    var map = Map<String, String>.from(_NunitoTextStyles.mobileStylesMap[this]!);
    if (color != null) map['color'] = color.toCss;
    if (fontFamily.isNotEmpty) map['font-family'] = fontFamily;
    if (fontWeight != null) map['font-weight'] = fontWeight.value;
    if (fontSize != null) map['font-size'] = '${fontSize}px';
    if (lineHeight != null) map['line-height'] = lineHeight.toString();
    return map.entries.map((e) => '${e.key}: ${e.value}').join('; ') + ';';
  }
}

abstract class _NunitoTextStyles implements AppFontsNunito {
  static double extraSize = 1.0;

  static Map<String, String> _buildNunito(
      String family, // Ise pass hone do, par hum andar explicit Nunito lagayenge
      double size, {
        FontWeight? weight,
        double? height,
      }) {
    var map = <String, String>{
      // YAHAN FIX KIYA HAI: Browser ko exact font milega ab
      'font-family': "'Nunito', sans-serif",
      'font-size': '${size + extraSize}px',
      'color': RSColor.fontColor.toCss,
    };
    if (weight != null) map['font-weight'] = weight.value;
    if (height != null) map['line-height'] = height.toString();
    return map;
  }

  static final Map<NunitoStyle, Map<String, String>> mobileStylesMap = {
    NunitoStyle.f7_S: _buildNunito(AppFontsNunito.nunitoSemiBold, 7, weight: FontWeight.w600),
    NunitoStyle.f7_B: _buildNunito(AppFontsNunito.nunitoBold, 7, weight: FontWeight.bold),
    NunitoStyle.f7_L: _buildNunito(AppFontsNunito.nunitoLight, 7, weight: FontWeight.w300),
    NunitoStyle.f7_T: _buildNunito(AppFontsNunito.nunitoThin, 7, weight: FontWeight.w100),
    NunitoStyle.f7_R: _buildNunito(AppFontsNunito.nunitoRegular, 7, weight: FontWeight.normal),
    NunitoStyle.f7_M: _buildNunito(AppFontsNunito.nunitoMedium, 7, weight: FontWeight.w500),

    NunitoStyle.f8_S: _buildNunito(AppFontsNunito.nunitoSemiBold, 8, weight: FontWeight.w600),
    NunitoStyle.f8_B: _buildNunito(AppFontsNunito.nunitoBold, 8, weight: FontWeight.bold),
    NunitoStyle.f8_L: _buildNunito(AppFontsNunito.nunitoLight, 8, weight: FontWeight.w300),
    NunitoStyle.f8_T: _buildNunito(AppFontsNunito.nunitoThin, 8, weight: FontWeight.w100),
    NunitoStyle.f8_R: _buildNunito(AppFontsNunito.nunitoRegular, 8, weight: FontWeight.normal),
    NunitoStyle.f8_M: _buildNunito(AppFontsNunito.nunitoMedium, 8, weight: FontWeight.w500),

    NunitoStyle.f10_S: _buildNunito(AppFontsNunito.nunitoSemiBold, 10, weight: FontWeight.w600),
    NunitoStyle.f10_B: _buildNunito(AppFontsNunito.nunitoBold, 10, weight: FontWeight.bold),
    NunitoStyle.f10_L: _buildNunito(AppFontsNunito.nunitoLight, 10, weight: FontWeight.w300),
    NunitoStyle.f10_T: _buildNunito(AppFontsNunito.nunitoThin, 10, weight: FontWeight.w100),
    NunitoStyle.f10_R: _buildNunito(AppFontsNunito.nunitoRegular, 10, weight: FontWeight.normal),
    NunitoStyle.f10_M: _buildNunito(AppFontsNunito.nunitoMedium, 10, weight: FontWeight.w500),

    NunitoStyle.f11_S: _buildNunito(AppFontsNunito.nunitoSemiBold, 11, weight: FontWeight.w600),
    NunitoStyle.f11_B: _buildNunito(AppFontsNunito.nunitoBold, 11, weight: FontWeight.bold),
    NunitoStyle.f11_L: _buildNunito(AppFontsNunito.nunitoLight, 11, weight: FontWeight.w300),
    NunitoStyle.f11_T: _buildNunito(AppFontsNunito.nunitoThin, 11, weight: FontWeight.w100),
    NunitoStyle.f11_R: _buildNunito(AppFontsNunito.nunitoRegular, 11, weight: FontWeight.normal),
    NunitoStyle.f11_M: _buildNunito(AppFontsNunito.nunitoMedium, 11, weight: FontWeight.w500),

    NunitoStyle.f12_S: _buildNunito(AppFontsNunito.nunitoSemiBold, 12, weight: FontWeight.w600),
    NunitoStyle.f12_B: _buildNunito(AppFontsNunito.nunitoBold, 12, weight: FontWeight.bold),
    NunitoStyle.f12_L: _buildNunito(AppFontsNunito.nunitoLight, 12, weight: FontWeight.w300),
    NunitoStyle.f12_T: _buildNunito(AppFontsNunito.nunitoThin, 12, weight: FontWeight.w100),
    NunitoStyle.f12_R: _buildNunito(AppFontsNunito.nunitoRegular, 12, weight: FontWeight.normal),
    NunitoStyle.f12_M: _buildNunito(AppFontsNunito.nunitoMedium, 12, weight: FontWeight.w500),

    NunitoStyle.f14_S: _buildNunito(AppFontsNunito.nunitoSemiBold, 14, weight: FontWeight.w600),
    NunitoStyle.f14_B: _buildNunito(AppFontsNunito.nunitoBold, 14, weight: FontWeight.bold),
    NunitoStyle.f14_L: _buildNunito(AppFontsNunito.nunitoLight, 14, weight: FontWeight.w300),
    NunitoStyle.f14_T: _buildNunito(AppFontsNunito.nunitoThin, 14, weight: FontWeight.w100),
    NunitoStyle.f14_R: _buildNunito(AppFontsNunito.nunitoRegular, 14, weight: FontWeight.normal),
    NunitoStyle.f14_M: _buildNunito(AppFontsNunito.nunitoMedium, 14, weight: FontWeight.w500),

    NunitoStyle.f16_S: _buildNunito(AppFontsNunito.nunitoSemiBold, 16, weight: FontWeight.w600),
    NunitoStyle.f16_B: _buildNunito(AppFontsNunito.nunitoBold, 16, weight: FontWeight.bold),
    NunitoStyle.f16_L: _buildNunito(AppFontsNunito.nunitoLight, 16, weight: FontWeight.w300),
    NunitoStyle.f16_T: _buildNunito(AppFontsNunito.nunitoThin, 16, weight: FontWeight.w100),
    NunitoStyle.f16_R: _buildNunito(AppFontsNunito.nunitoRegular, 16, weight: FontWeight.normal),
    NunitoStyle.f16_M: _buildNunito(AppFontsNunito.nunitoMedium, 16, weight: FontWeight.w500),

    NunitoStyle.f18_S: _buildNunito(AppFontsNunito.nunitoSemiBold, 18, weight: FontWeight.w600),
    NunitoStyle.f18_B: _buildNunito(AppFontsNunito.nunitoBold, 18, weight: FontWeight.bold),
    NunitoStyle.f18_L: _buildNunito(AppFontsNunito.nunitoLight, 18, weight: FontWeight.w300),
    NunitoStyle.f18_T: _buildNunito(AppFontsNunito.nunitoThin, 18, weight: FontWeight.w100),
    NunitoStyle.f18_R: _buildNunito(AppFontsNunito.nunitoRegular, 18, weight: FontWeight.normal),
    NunitoStyle.f18_M: _buildNunito(AppFontsNunito.nunitoMedium, 18, weight: FontWeight.w500),

    NunitoStyle.f20_B: _buildNunito(AppFontsNunito.nunitoBold, 20, weight: FontWeight.bold),
    NunitoStyle.f20_R: _buildNunito(AppFontsNunito.nunitoRegular, 20, weight: FontWeight.normal),
    NunitoStyle.f20_S: _buildNunito(AppFontsNunito.nunitoSemiBold, 20, weight: FontWeight.w600),
    NunitoStyle.f20_M: _buildNunito(AppFontsNunito.nunitoMedium, 20, weight: FontWeight.w500),
    NunitoStyle.f20_T: _buildNunito(AppFontsNunito.nunitoThin, 20, weight: FontWeight.w100),
    NunitoStyle.f20_L: _buildNunito(AppFontsNunito.nunitoLight, 20, weight: FontWeight.w300),

    NunitoStyle.f22_R: _buildNunito(AppFontsNunito.nunitoRegular, 22, weight: FontWeight.normal),
    NunitoStyle.f22_B: _buildNunito(AppFontsNunito.nunitoRegular, 22, weight: FontWeight.bold),
    NunitoStyle.f24_R: _buildNunito(AppFontsNunito.nunitoRegular, 24, weight: FontWeight.normal),
    NunitoStyle.f24_B: _buildNunito(AppFontsNunito.nunitoRegular, 24, weight: FontWeight.bold),
    NunitoStyle.f26_R: _buildNunito(AppFontsNunito.nunitoRegular, 26, weight: FontWeight.normal),
    NunitoStyle.f28_R: _buildNunito(AppFontsNunito.nunitoRegular, 28, weight: FontWeight.normal),
    NunitoStyle.f28_B: _buildNunito(AppFontsNunito.nunitoRegular, 28, weight: FontWeight.bold),
    NunitoStyle.f30_R: _buildNunito(AppFontsNunito.nunitoRegular, 30, weight: FontWeight.normal),
    NunitoStyle.f32_B: _buildNunito(AppFontsNunito.nunitoBold, 32, weight: FontWeight.bold),
    NunitoStyle.f36_B: _buildNunito(AppFontsNunito.nunitoBold, 36, weight: FontWeight.bold),
    NunitoStyle.f40_R: _buildNunito(AppFontsNunito.nunitoRegular, 40, weight: FontWeight.normal, height: 1.0),
    NunitoStyle.f50_R: _buildNunito(AppFontsNunito.nunitoRegular, 50, weight: FontWeight.normal, height: 1.0),
    NunitoStyle.f60_B: _buildNunito(AppFontsNunito.nunitoBold, 60, weight: FontWeight.bold, height: 1.0),
    NunitoStyle.f64_R: _buildNunito(AppFontsNunito.nunitoRegular, 64, weight: FontWeight.normal, height: 1.0),
    NunitoStyle.f64_EB: _buildNunito(AppFontsNunito.nunitoExtraBold, 64, weight: FontWeight.w800, height: 1.0),
  };
}