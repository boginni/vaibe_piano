import 'package:flutter/material.dart';

import '../../../domain/dto/entities/instrument_view/instrument_view_enum.dart';
import '../../../domain/dto/entities/instrument_view/piano_span_entity.dart';
import '../../../domain/dto/entities/instrument_view/violin_position_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../effects/components/note_effects_widget.dart';
import '../../effects/controllers/note_effect_enum.dart';
import '../../effects/controllers/note_effects_store.dart';
import '../../instrument_view/piano/components/piano_key_layout.dart';
import '../../instrument_view/violin/components/violin_layout.dart';
import '../../instrument_view/violin/controllers/violin_store.dart';
import '../../play_along/controllers/play_along_store.dart';

class ShellNoteEffectsComponent extends StatelessWidget {
  const ShellNoteEffectsComponent({
    super.key,
    required this.store,
    required this.songStore,
    required this.violinStore,
    required this.view,
    required this.pianoSpan,
    required this.child,
  });

  final NoteEffectsStore store;
  final PianoSpanEntity Function(double width) pianoSpan;
  final PlayAlongStore songStore;
  final ViolinStore violinStore;
  final InstrumentViewEnum view;

  final Widget child;

  /// The far end of a key, where the falling notes land, or the place on the
  /// string that is stopped.
  Offset? _placeOf(int note, Size size) {
    final strings = view.strings;

    if (strings == null) {
      final span = pianoSpan(size.width);

      return span.contains(note)
          ? PianoKeyLayout(size, span: span).keyRect(note).topCenter
          : null;
    }

    final position = ViolinPositionEntity.of(note, strings: strings);

    if (position == null) {
      return null;
    }

    final layout = ViolinLayout(
      size,
      zoom: violinStore.zoom,
      strings: strings,
    );

    final y = layout.tapeY(position.tape);

    return Offset(layout.stringX(position.string, y: y), y);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final colors = context.instrumentColors;

    Color color(NoteEffectItemStore effectItem) {
      if (effectItem.effect == NoteEffectEnum.wrong) {
        return scheme.error;
      }

      final index = switch (songStore.state) {
        PlayAlongStoreSuccessState(:final song) when effectItem.part != null =>
          song.instruments.indexWhere((i) => i.part == effectItem.part),
        _ => -1,
      };

      return index < 0 ? scheme.primary : colors.ofHand(index, effectItem.hand);
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned.fill(
          child: NoteEffectsWidget(store: store, place: _placeOf, color: color),
        ),
      ],
    );
  }
}
