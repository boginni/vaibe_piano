import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:sheet_music/sheet_music.dart';

import '../../app/extensions/context_extensions.dart';
import '../../app/widgets/sheet_controls_widget.dart';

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

  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final colors = ScoreColors.of(
      context.colorScheme,
      parts,
      fontFamily: context.textTheme.bodyMedium?.fontFamily,
      followTheme: true,
    );

    return ColoredBox(
      color: colors.paper,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: SheetControlsWidget.clearance),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: ScoreView(
              controller: scoreView,
              playhead: playhead,
              colors: colors,
              onSeek: onSeek,
              allHiddenText: context.l10n.every_part_is_hidden,
              markers: _loopMarkers(
                sheetScheme(context.colorScheme, followTheme: true),
              ),
              traces: traces,
            ),
          ),
        ),
      ),
    );
  }

  List<ScoreMarkerEntity> _loopMarkers(ColorScheme sheet) {
    final startQuarters = loopStart;
    final endQuarters = loopEnd;

    return [
      if (startQuarters != null)
        ScoreMarkerEntity(quarters: startQuarters, color: sheet.onSurface),
      if (endQuarters != null)
        ScoreMarkerEntity(
          quarters: endQuarters,
          color: sheet.error,
          kind: ScoreMarkerKindEnum.end,
        ),
    ];
  }
}
