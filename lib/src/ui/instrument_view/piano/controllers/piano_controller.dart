import '../../../../domain/dto/entities/instrument_view/piano_span_entity.dart';
import 'piano_store.dart';

/// Moves the keys shown when not all of them fit.
class PianoController {
  const PianoController({required this.store});

  final PianoStore store;

  void moveSpan(int whites) {
    store.span = store.span.movedBy(whites);
  }

  void showSpanAround(int note) {
    store.span = PianoSpanEntity.around(note, whites: store.span.whiteCount);
  }

  /// Called every frame: the span stays put while it shows them all.
  void followNotes(Iterable<int> notes) {
    if (store.touchSized == false) {
      return;
    }

    store.span = store.span.following(notes);
  }
}
