import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/instrument_view/piano_span_entity.dart';
import 'package:vaibe_piano/src/ui/instrument_view/piano/controllers/piano_controller.dart';
import 'package:vaibe_piano/src/ui/instrument_view/piano/controllers/piano_store.dart';

void main() {
  test('given a touch screen '
      'when notes above the keys shown are to be played '
      'then the keys move up to show them, telling the view once', () {
    final store = PianoStore(touchSized: true);
    final controller = PianoController(store: store);
    var changes = 0;
    store.addListener(() => changes++);

    controller
      ..followNotes([84])
      ..followNotes([84]);

    expect(store.span.contains(84), isTrue);
    expect(changes, 1);
  });

  test('given a computer '
      'when notes are to be played anywhere '
      'then all keys show and nothing moves', () {
    final store = PianoStore();
    final before = store.span;

    PianoController(store: store).followNotes([100]);

    expect(store.span, same(before));
    expect(store.spanAt(500), PianoSpanEntity.full);
  });

  test('given a touch screen '
      'when it is narrow or wide '
      'then a span shows on the narrow one and all keys on the wide one', () {
    final store = PianoStore(touchSized: true);

    expect(store.spanAt(780), store.span);
    expect(store.spanAt(1400), PianoSpanEntity.full);
  });
}
