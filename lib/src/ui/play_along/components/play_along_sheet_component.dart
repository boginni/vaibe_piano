import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:sheet_music/sheet_music.dart';

import '../../app/extensions/context_extensions.dart';

class PlayAlongSheetComponent extends StatelessWidget {
  const PlayAlongSheetComponent({
    super.key,
    required this.scoreView,
    required this.playhead,
    required this.parts,
    required this.onSeek,
    this.traces,
    this.loopStart,
    this.loopEnd,
    this.maxWidth = double.infinity,
  });

  final ScoreViewController scoreView;
  final ScorePlayhead playhead;
  final List<String> parts;
  final ValueChanged<Duration> onSeek;
  final ScoreTraceStore? traces;
  final double? loopStart;
  final double? loopEnd;

  // The lines run no wider than this, centred on the paper.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: sheetPaper,
      // The view lays out every line; scrolling them is left to its host.
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: ScoreView(
              controller: scoreView,
              playhead: playhead,
              colors: ScoreColors.of(
                context.colorScheme,
                parts,
                fontFamily: context.textTheme.bodyMedium?.fontFamily,
              ),
              onSeek: onSeek,
              allHiddenText: context.l10n.every_part_is_hidden,
              markers: _loopMarkers(sheetScheme(context.colorScheme)),
              traces: traces,
            ),
          ),
        ),
      ),
    );
  }

  // The sheet is always dark: the colors come from its own scheme.
  List<ScoreMarkerEntity> _loopMarkers(ColorScheme sheet) => [
    if (loopStart case final start?)
      ScoreMarkerEntity(quarters: start, color: sheet.onSurface),
    if (loopEnd case final end?)
      ScoreMarkerEntity(
        quarters: end,
        color: sheet.error,
        kind: ScoreMarkerKindEnum.end,
      ),
  ];
}
