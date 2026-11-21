import 'package:flutter/material.dart';

@immutable
class BambooColors extends ThemeExtension<BambooColors> {
  const BambooColors({
    required this.bg,
    required this.card,
    required this.ink,
    required this.muted,
    required this.green,
    required this.dark,
    required this.lime,
    required this.line,
    required this.nav,
    required this.shadowColor,
  });

  final Color bg;
  final Color card;
  final Color ink;
  final Color muted;
  final Color green;
  final Color dark;
  final Color lime;
  final Color line;
  final Color nav;
  final Color shadowColor;

  static const light = BambooColors(
    bg: Color(0xFFF1F5E9),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF12261A),
    muted: Color(0xFF667A6B),
    green: Color(0xFF2E8B57),
    dark: Color(0xFF0F3D2A),
    lime: Color(0xFFB6E36B),
    line: Color(0xFFE1E9D6),
    nav: Color(0xDBFFFFFF),
    shadowColor: Color(0x24144628),
  );

  static const night = BambooColors(
    bg: Color(0xFF0C1710),
    card: Color(0xFF16241B),
    ink: Color(0xFFE8F3E6),
    muted: Color(0xFF8FA496),
    green: Color(0xFF2E8B57),
    dark: Color(0xFF0F3D2A),
    lime: Color(0xFFB6E36B),
    line: Color(0xFF243529),
    nav: Color(0xE016241B),
    shadowColor: Color(0x66000000),
  );

  List<BoxShadow> get shadow => [
    BoxShadow(color: shadowColor, blurRadius: 30, offset: const Offset(0, 10)),
  ];

  static BambooColors of(BuildContext context) {
    final colors = Theme.of(context).extension<BambooColors>();
    assert(colors != null, 'BambooColors is missing from the theme');
    return colors ?? light;
  }

  @override
  BambooColors copyWith({
    Color? bg,
    Color? card,
    Color? ink,
    Color? muted,
    Color? green,
    Color? dark,
    Color? lime,
    Color? line,
    Color? nav,
    Color? shadowColor,
  }) {
    return BambooColors(
      bg: bg ?? this.bg,
      card: card ?? this.card,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      green: green ?? this.green,
      dark: dark ?? this.dark,
      lime: lime ?? this.lime,
      line: line ?? this.line,
      nav: nav ?? this.nav,
      shadowColor: shadowColor ?? this.shadowColor,
    );
  }

  @override
  BambooColors lerp(ThemeExtension<BambooColors>? other, double t) {
    if (other is! BambooColors) return this;
    return BambooColors(
      bg: Color.lerp(bg, other.bg, t)!,
      card: Color.lerp(card, other.card, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      green: Color.lerp(green, other.green, t)!,
      dark: Color.lerp(dark, other.dark, t)!,
      lime: Color.lerp(lime, other.lime, t)!,
      line: Color.lerp(line, other.line, t)!,
      nav: Color.lerp(nav, other.nav, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
    );
  }
}

class BambooType {
  static const displayFamily = 'BricolageGrotesque';
  static const bodyFamily = 'Figtree';

  static TextStyle display(double size, Color color, {FontWeight weight = FontWeight.w700, double height = 1.08}) {
    return TextStyle(
      fontFamily: displayFamily,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: -0.4,
    );
  }

  static TextStyle body(double size, Color color, {FontWeight weight = FontWeight.w400, double height = 1.4}) {
    return TextStyle(
      fontFamily: bodyFamily,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }
}

ThemeData buildBambooTheme(BambooColors colors, Brightness brightness) {
  final scheme = ColorScheme(
    brightness: brightness,
    primary: colors.green,
    onPrimary: Colors.white,
    secondary: colors.lime,
    onSecondary: colors.dark,
    error: const Color(0xFFE5484D),
    onError: Colors.white,
    surface: colors.card,
    onSurface: colors.ink,
  );
  final base = ThemeData(useMaterial3: true, brightness: brightness, colorScheme: scheme);
  final outline = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: colors.line, width: 1.5),
  );
  return base.copyWith(
    scaffoldBackgroundColor: colors.bg,
    extensions: [colors],
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    textTheme: base.textTheme.apply(
      fontFamily: BambooType.bodyFamily,
      bodyColor: colors.ink,
      displayColor: colors.ink,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.bg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      hintStyle: BambooType.body(15, colors.muted),
      border: outline,
      enabledBorder: outline,
      focusedBorder: outline.copyWith(borderSide: BorderSide(color: colors.green, width: 1.5)),
    ),
  );
}
