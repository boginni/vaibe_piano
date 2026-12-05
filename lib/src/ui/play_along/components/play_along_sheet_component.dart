import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:sheet_music/sheet_music.dart';

import '../../app/extensions/context_extensions.dart';

class PlayAlongSheetComponent extends StatefulWidget {
  const PlayAlongSheetComponent({
    super.key,
    required this.scoreView,
    required this.playhead,
    required this.parts,
    required this.onAdvance,
    required this.onSeek,
    this.loopStart,
    this.loopEnd,
  });

  final ScoreViewController scoreView;
  final ScorePlayhead playhead;
  final List<String> parts;
  final ValueChanged<Duration> onAdvance;
  final ValueChanged<Duration> onSeek;
  final double? loopStart;
  final double? loopEnd;

  @override
  State<PlayAlongSheetComponent> createState() =>
      _PlayAlongSheetComponentState();
}

class _PlayAlongSheetComponentState extends State<PlayAlongSheetComponent>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    widget.onAdvance(elapsed - _last);
    _last = elapsed;
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: sheetPaper,
      // The view lays out every line; scrolling them is left to its host.
      child: SingleChildScrollView(
        child: ScoreView(
          controller: widget.scoreView,
          playhead: widget.playhead,
          colors: ScoreColors.of(
            context.colorScheme,
            widget.parts,
            fontFamily: context.textTheme.bodyMedium?.fontFamily,
          ),
          onSeek: widget.onSeek,
          allHiddenText: context.l10n.every_part_is_hidden,
          markers: _loopMarkers(sheetScheme(context.colorScheme)),
        ),
      ),
    );
  }

  // The sheet is always dark: the colors come from its own scheme.
  List<ScoreMarkerEntity> _loopMarkers(ColorScheme sheet) => [
    if (widget.loopStart case final start?)
      ScoreMarkerEntity(quarters: start, color: sheet.onSurface),
    if (widget.loopEnd case final end?)
      ScoreMarkerEntity(
        quarters: end,
        color: sheet.error,
        kind: ScoreMarkerKind.end,
      ),
  ];
}
