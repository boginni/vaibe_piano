import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../../domain/dto/entities/instrument_view/piano_span_entity.dart';
import 'piano_key_layout.dart';
import 'piano_span_strip_painter.dart';

/// All 88 keys, small, with the ones shown below framed: a touch or a drag
/// shows the keys around it, the arrows move them an octave.
class PianoSpanStripWidget extends StatelessWidget {
  const PianoSpanStripWidget({
    super.key,
    required this.span,
    required this.onMove,
    required this.onShowAround,
    this.height = 28,
    this.octave = 7,
  });

  final PianoSpanEntity span;
  final ValueChanged<int> onMove;
  final ValueChanged<int> onShowAround;
  final double height;
  final int octave;

  void _showAroundPointer(Offset position, double width) {
    final note = PianoKeyLayout(Size(width, height)).noteAt(
      Offset(position.dx.clamp(0, width - 1), height / 2),
    );

    if (note != null) {
      onShowAround(note);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: height,
      child: Row(
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            tooltip: l10n.an_octave_lower,
            onPressed: span.lowest > PianoSpanEntity.full.lowest
                ? () => onMove(-octave)
                : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) {
                    _showAroundPointer(details.localPosition, width);
                  },
                  onHorizontalDragUpdate: (details) {
                    _showAroundPointer(details.localPosition, width);
                  },
                  child: CustomPaint(
                    size: Size(width, height),
                    painter: PianoSpanStripPainter(
                      span: span,
                      frame: scheme.primary,
                    ),
                  ),
                );
              },
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            tooltip: l10n.an_octave_higher,
            onPressed: span.highest < PianoSpanEntity.full.highest
                ? () => onMove(octave)
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}
