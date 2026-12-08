import 'package:flutter/material.dart';

import '../theme/instrument_colors.dart';

extension ContextExtension on BuildContext {
  ThemeData get theme => Theme.of(this);

  TextTheme get textTheme => Theme.of(this).textTheme;

  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  InstrumentColors get instrumentColors =>
      Theme.of(this).extension<InstrumentColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? InstrumentColors.dark
          : InstrumentColors.light);
}
