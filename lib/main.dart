import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'theme/my_colors.dart';
// ignore: unused_import
import 'theme/theme_extension.dart';

void main() {
  runApp(const LifeTrackerApp());
}

class LifeTrackerApp extends StatelessWidget {
  const LifeTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CuentaMelo',
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: MyColors.light.bgDark,
        primaryColor: MyColors.light.primary,
        colorScheme: ColorScheme.light(
          primary: MyColors.light.primary,
          secondary: MyColors.light.secondary,
          surface: MyColors.light.bgLight,
          error: MyColors.light.danger,
          onPrimary: MyColors.light.bgLight,
          onSurface: MyColors.light.text,
        ),
        extensions: [MyColors.light],
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: MyColors.light.primary,
          selectionColor: MyColors.light.primary.withValues(alpha: 0.3),
          selectionHandleColor: MyColors.light.primary,
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: MyColors.dark.bgDark,
        primaryColor: MyColors.dark.primary,
        colorScheme: ColorScheme.dark(
          primary: MyColors.dark.primary,
          secondary: MyColors.dark.secondary,
          surface: MyColors.dark.bgLight,
          error: MyColors.dark.danger,
          onPrimary: MyColors.dark.bgDark,
          onSurface: MyColors.dark.text,
        ),
        extensions: [MyColors.dark],
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: MyColors.dark.primary,
          selectionColor: MyColors.dark.primary.withValues(alpha: 0.3),
          selectionHandleColor: MyColors.dark.primary,
        ),
      ),
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      home: const LifeTrackerHomePage(),
    );
  }
}
