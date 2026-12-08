import 'package:flutter/material.dart';

import '../../../domain/dto/entities/practice_layout_enum.dart';

// Sets out the song and the instrument as the layout says: the instrument
// across the bottom (a keyboard) or down the left (a fingerboard,
// `sideways`). Without the song, its space shows the status instead.
class PracticeLayoutComponent extends StatelessWidget {
  const PracticeLayoutComponent({
    super.key,
    required this.layout,
    required this.sideways,
    required this.song,
    required this.status,
    required this.instrument,
  });

  final PracticeLayoutEnum layout;
  final bool sideways;
  final Widget song;
  final Widget status;
  final Widget instrument;

  static const gap = 32.0;

  @override
  Widget build(BuildContext context) {
    final main = switch (layout) {
      PracticeLayoutEnum.songAndInstrument || PracticeLayoutEnum.song => song,
      PracticeLayoutEnum.instrument => Center(child: status),
    };
    if (layout == PracticeLayoutEnum.song) {
      return main;
    }
    return sideways
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              instrument,
              // Apart from the lanes of notes beside it, so the strings
              // aren't mistaken for them.
              const SizedBox(width: gap),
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
