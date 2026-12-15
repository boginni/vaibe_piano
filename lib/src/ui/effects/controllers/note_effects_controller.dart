import 'dart:ui';

import '../../../domain/dto/entities/settings/note_effect_style_enum.dart';
import '../../../domain/dto/entities/sound/sound_character_entity.dart';
import 'note_effect_enum.dart';
import 'note_effects_store.dart';

class NoteEffectsController {
  const NoteEffectsController(this.load, {required this.store});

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

  void setStyle(NoteEffectStyleEnum style) => store.style = switch (style) {
    NoteEffectStyleEnum.glow => NoteEffectEnum.glow,
    NoteEffectStyleEnum.fire => NoteEffectEnum.fire,
    NoteEffectStyleEnum.cyber => NoteEffectEnum.cyber,
    NoteEffectStyleEnum.shapes => NoteEffectEnum.shapes,
  };

  void noteOn(
    int note, {
    required double strength,
    String? part,
    bool wrong = false,
    SoundCharacterEntity sound = const SoundCharacterEntity(),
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
      NoteEffectItemStore(
        effect: wrong ? NoteEffectEnum.wrong : store.style,
        note: note,
        part: part,
        strength: strength,
        start: now,
        sound: sound,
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
