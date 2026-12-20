import 'dart:ui';

import '../../../domain/dto/entities/play_along/note_hand_enum.dart';
import '../../../domain/dto/entities/settings/note_effect_pace_enum.dart';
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
    final shaders = <NoteEffectEnum, List<FragmentShader>>{};

    for (final effect in NoteEffectEnum.values) {
      final program = await load(effect.shader);

      shaders[effect] = [
        for (var i = 0; i < NoteEffectsStore.most; i++)
          program.fragmentShader(),
      ];
    }

    store.useShaders(shaders);
  }

  void setEnabled(bool isOn) => store.enabled = isOn;

  void setStyle(NoteEffectStyleEnum style) => store.style = switch (style) {
    NoteEffectStyleEnum.glow => NoteEffectEnum.glow,
    NoteEffectStyleEnum.fire => NoteEffectEnum.fire,
    NoteEffectStyleEnum.cyber => NoteEffectEnum.cyber,
    NoteEffectStyleEnum.shapes => NoteEffectEnum.shapes,
  };

  void setPace(NoteEffectPaceEnum pace) => store.pace = pace;

  void noteOn(
    int note, {
    required double strength,
    String? part,
    NoteHandEnum hand = NoteHandEnum.either,
    bool isWrong = false,
    SoundCharacterEntity sound = const SoundCharacterEntity(),
  }) {
    if (store.enabled == false) {
      return;
    }

    final now = store.now;
    final effect = isWrong ? NoteEffectEnum.wrong : store.style;

    store.removeOver(now);

    if (store.effects.length == NoteEffectsStore.most) {
      store.removeOldest();
    }

    store.effects.add(
      NoteEffectItemStore(
        effect: effect,
        note: note,
        part: part,
        hand: hand,
        strength: strength,
        start: now,
        sound: sound,
        shader: store.takeShader(effect),
      ),
    );

    store.played();
  }

  void noteOff(int note, {String? part}) {
    for (final effect in store.effects) {
      if (effect.note == note && effect.part == part) {
        effect.end ??= store.now;
      }
    }
  }

  void releaseAll() {
    for (final effect in store.effects) {
      effect.end ??= store.now;
    }
  }
}
