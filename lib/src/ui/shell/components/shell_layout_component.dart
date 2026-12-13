import 'package:flutter/material.dart';

import '../../../domain/dto/entities/shell/screen_layout_enum.dart';

class ShellLayoutComponent extends StatelessWidget {
  const ShellLayoutComponent({
    super.key,
    required this.layout,
    required this.sideways,
    required this.song,
    required this.status,
    required this.instrument,
    this.gap = 32,
  });

  final ScreenLayoutEnum layout;
  final bool sideways;
  final Widget song;
  final Widget status;
  final Widget instrument;

  final double gap;

  @override
  Widget build(BuildContext context) {
    final main = switch (layout) {
      ScreenLayoutEnum.songAndInstrument || ScreenLayoutEnum.song => song,
      ScreenLayoutEnum.instrument => Center(child: status),
    };

    if (layout == ScreenLayoutEnum.song) {
      return main;
    }

    return sideways
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              instrument,
              SizedBox(width: gap),
              Expanded(child: main),
            ],
          )
        : Column(
            children: [
              Expanded(child: main),
              instrument,
            ],
          );
  }
}
