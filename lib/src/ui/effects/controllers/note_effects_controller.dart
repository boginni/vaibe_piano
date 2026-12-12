import 'dart:ui';

import 'note_effect_enum.dart';
import 'note_effects_store.dart';

class NoteEffectsController {
  const NoteEffectsController(this.load, {required this.store});

  // A shader's program, by its asset.
  final Future<FragmentProgram> Function(String asset) load;
  final NoteEffectsStore store;

  Future<void> init() async {
    store.clock.start();
    store.shaders = {
      for (final effect in NoteEffectEnum.values)
        effect: (await load(effect.shader)).fragmentShader(),
    };
  }

  void setEnabled(bool on) => store.enabled = on;

  void noteOn(
    int note, {
    required double strength,
    String? part,
    bool wrong = false,
  }) {
    if (!store.enabled) {
      return;
    }
    final now = store.now;
    final effects = store.effects..removeWhere((e) => e.over(now));
    if (effects.length == NoteEffectsStore.most) {
      effects.removeAt(0);
    }
    effects.add(
      NoteEffectEntry(
        effect: wrong ? NoteEffectEnum.wrong : NoteEffectEnum.struck,
        note: note,
        part: part,
        strength: strength,
        start: now,
      ),
    );
    store.played();
  }

  void noteOff(int note, {String? part}) {
    for (final entry in store.effects) {
      if (entry.note == note && entry.part == part) {
        entry.end ??= store.now;
      }
    }
  }

  void releaseAll() {
    for (final entry in store.effects) {
      entry.end ??= store.now;
    }
  }
}
