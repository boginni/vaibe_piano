import 'package:flutter/material.dart';

import '../../../domain/dto/entities/song_view/song_view_enum.dart';

class SongViewSuccessComponent extends StatelessWidget {
  const SongViewSuccessComponent({
    super.key,
    required this.songView,
    required this.isViolin,
    required this.violinLanesWidth,
    required this.lanes,
    required this.sheet,
  });

  final SongViewEnum songView;
  final bool isViolin;
  final double violinLanesWidth;
  final Widget lanes;
  final Widget sheet;

  @override
  Widget build(BuildContext context) {
    return switch (songView) {
      SongViewEnum.sheet => sheet,
      SongViewEnum.falling when isViolin => Align(
        alignment: Alignment.centerLeft,
        child: SizedBox(width: violinLanesWidth, child: lanes),
      ),
      SongViewEnum.falling => lanes,
      SongViewEnum.fallingAndSheet when isViolin => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: violinLanesWidth, child: lanes),
          Expanded(child: sheet),
        ],
      ),
      SongViewEnum.fallingAndSheet => Column(
        children: [
          Expanded(flex: 2, child: sheet),
          Expanded(flex: 3, child: lanes),
        ],
      ),
    };
  }
}
