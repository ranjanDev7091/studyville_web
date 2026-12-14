// Pure Dart classes for Jaspr compatibility
import 'dart:math';

class Color {
  final int value;
  const Color(this.value);

  int get alpha => (0xff000000 & value) >> 24;
  int get red => (0x00ff0000 & value) >> 16;
  int get green => (0x0000ff00 & value) >> 8;
  int get blue => (0x000000ff & value) >> 0;

  double get opacity => alpha / 255.0;

  String toHex() {
    return '#${(value & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  String toRgba([double? overrideOpacity]) {
    final op = overrideOpacity ?? opacity;
    return 'rgba($red, $green, $blue, ${op.toStringAsFixed(2)})';
  }

  @override
  String toString() => toHex();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Color && other.value == value);

  @override
  int get hashCode => value.hashCode;
}

class MaterialColor extends Color {
  final Map<int, Color> _swatch;
  const MaterialColor(super.value, this._swatch);
  Color? operator [](int index) => _swatch[index];
}

class LinearGradient {
  final List<Color> colors;
  final String direction;

  const LinearGradient({
    required this.colors,
    this.direction = 'to bottom',
  });

  String toCss() {
    final colorStrs = colors.map((c) => c.toHex()).join(', ');
    return 'linear-gradient($direction, $colorStrs)';
  }

  @override
  String toString() => toCss();
}

// Studyville Theme Colors
abstract class RSColor {
  static const MaterialColor materialPrimaryColor = MaterialColor(
    0xff066199,
    <int, Color>{
      50: Color(0xfff8d998),
      100: Color(0xfff8d283),
      200: Color(0xfff3c972),
      300: Color(0xffefc160),
      400: Color(0xffefb741),
      500: Color(0xffe6a827),
      600: Color(0xffD69A1E),
      700: Color(0xffbd8717),
      800: Color(0xffa37412),
      900: Color(0xff7c580c),
    },
  );

  static final List<Color> _primaries = [
    const Color(0xFFF44336), const Color(0xFFE91E63), const Color(0xFF9C27B0),
    const Color(0xFF673AB7), const Color(0xFF3F51B5), const Color(0xFF2196F3),
    const Color(0xFF03A9F4), const Color(0xFF00BCD4), const Color(0xFF009688),
    const Color(0xFF4CAF50), const Color(0xFF8BC34A), const Color(0xFFCDDC39),
    const Color(0xFFFFEB3B), const Color(0xFFFFC107), const Color(0xFFFF9800),
    const Color(0xFFFF5722), const Color(0xFF795548), const Color(0xFF607D8B),
  ];

  MaterialColor get randomColor =>
      MaterialColor(_primaries[Random().nextInt(_primaries.length)].value, const {});

  static const Color transparent = Color(0x00000000);
  static const Color cboPrimaryDark = Color(0xff00386a);
  static const Color cboPrimaryLight = Color(0xffe6a827);
  static const Color cboPrimary = Color(0xffD69A1E);
  static const Color primary = Color(0xffD69A1E);
  static const Color primarySoft = Color(0xffa37412);
  static const Color dark = Color(0xFF0E5367);
  static const Color medieum = Color(0xFF2F93AF);
  static const Color light = Color(0xFFD3F0F8);
  static const Color primaryExtraSoft = Color(0xFFEFF3FC);
  static const Color secondarySoft = Color(0xFF9D9D9D);
  static const Color secondaryExtraSoft = Color(0xFFE9E9E9);
  static const Color error = Color(0xFFD00E0E);
  static const Color success = Color(0xFF16AE26);
  static const Color warning = Color(0xFFEB8600);
  static const Color white = Color(0xFFFFFFFF);
  static const Color fontColor = Color(0xFF003D67);
  static const Color cbtGrey = Color(0xFFABA8A8);
  static const Color cbtPrimarColor = Color(0xffe6a827);
  static const Color cbtBlack = Color(0xff000000);
  static const Color cbtblue = Color(0xff6C63FF);

  static const Color borderSideColor = Color(0x42000000); // Colors.black26
  static Color get borderSideFocusedColor => primary;
  static MaterialColor get primaryColor => materialPrimaryColor;

  static Color? colorFromHex(String? hex) {
    if (hex?.isNotEmpty ?? false) {
      final clean = hex!.replaceAll('#', '').trim();
      return Color(int.parse(clean.length == 6 ? clean : clean.substring(0, 6), radix: 16) + 0xFF000000);
    }
    return null;
  }

  static LinearGradient primaryGradient = const LinearGradient(
    colors: [Color(0xff2B83FF), Color(0xff0C418C)],
    direction: 'to bottom',
  );

  static LinearGradient primaryGradient1 = const LinearGradient(
    colors: [Color(0xff00ffe2), Color(0xffffffff)],
    direction: 'to bottom',
  );

  static LinearGradient secondaryGradient = const LinearGradient(
    colors: [Color(0xffffffff), Color(0xffffffff)],
    direction: 'to bottom',
  );

  static LinearGradient secondaryGradientLR = const LinearGradient(
    colors: [Color(0xff121045), Color(0xff0B336C)],
    direction: 'to right',
  );

  static LinearGradient accentGradient = const LinearGradient(
    colors: [Color(0xff00EBF5), Color(0xff00F3AE)],
    direction: 'to right',
  );
}