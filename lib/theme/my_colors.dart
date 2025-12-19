import 'package:flutter/material.dart';
import 'app_palette.dart';

@immutable
class MyColors extends ThemeExtension<MyColors> {
  final Color bgDark;
  final Color bg;
  final Color bgLight;
  final Color text;
  final Color textMuted;
  final Color highlight;
  final Color border;
  final Color borderMuted;
  final Color primary;
  final Color secondary;
  final Color success;
  final Color warning;
  final Color danger;
  final Color info;

  const MyColors({
    required this.bgDark,
    required this.bg,
    required this.bgLight,
    required this.text,
    required this.textMuted,
    required this.highlight,
    required this.border,
    required this.borderMuted,
    required this.primary,
    required this.secondary,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
  });

  static const light = MyColors(
    bgDark: AppPalette.lightBgDark,
    bg: AppPalette.lightBg,
    bgLight: AppPalette.lightBgLight,
    text: AppPalette.lightText,
    textMuted: AppPalette.lightTextMuted,
    highlight: AppPalette.lightHighlight,
    border: AppPalette.lightBorder,
    borderMuted: AppPalette.lightBorderMuted,
    primary: AppPalette.lightPrimary,
    secondary: AppPalette.lightSecondary,
    success: AppPalette.lightSuccess,
    warning: AppPalette.lightWarning,
    danger: AppPalette.lightDanger,
    info: AppPalette.lightInfo,
  );

  static const dark = MyColors(
    bgDark: AppPalette.darkBgDark,
    bg: AppPalette.darkBg,
    bgLight: AppPalette.darkBgLight,
    text: AppPalette.darkText,
    textMuted: AppPalette.darkTextMuted,
    highlight: AppPalette.darkHighlight,
    border: AppPalette.darkBorder,
    borderMuted: AppPalette.darkBorderMuted,
    primary: AppPalette.darkPrimary,
    secondary: AppPalette.darkSecondary,
    success: AppPalette.darkSuccess,
    warning: AppPalette.darkWarning,
    danger: AppPalette.darkDanger,
    info: AppPalette.darkInfo,
  );

  @override
  ThemeExtension<MyColors> copyWith({
    Color? bgDark,
    Color? bg,
    Color? bgLight,
    Color? text,
    Color? textMuted,
    Color? highlight,
    Color? border,
    Color? borderMuted,
    Color? primary,
    Color? secondary,
    Color? success,
    Color? warning,
    Color? danger,
    Color? info,
  }) {
    return MyColors(
      bgDark: bgDark ?? this.bgDark,
      bg: bg ?? this.bg,
      bgLight: bgLight ?? this.bgLight,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      highlight: highlight ?? this.highlight,
      border: border ?? this.border,
      borderMuted: borderMuted ?? this.borderMuted,
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      info: info ?? this.info,
    );
  }

  @override
  ThemeExtension<MyColors> lerp(ThemeExtension<MyColors>? other, double t) {
    if (other is! MyColors) {
      return this;
    }
    return MyColors(
      bgDark: Color.lerp(bgDark, other.bgDark, t)!,
      bg: Color.lerp(bg, other.bg, t)!,
      bgLight: Color.lerp(bgLight, other.bgLight, t)!,
      text: Color.lerp(text, other.text, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      highlight: Color.lerp(highlight, other.highlight, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderMuted: Color.lerp(borderMuted, other.borderMuted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }
}
