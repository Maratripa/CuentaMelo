import 'package:flutter/material.dart';
import 'my_colors.dart';

extension BuildContextThemeExtension on BuildContext {
  MyColors get theme => Theme.of(this).extension<MyColors>()!;
}
