import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/sound/sound_character_entity.dart';
import 'note_effect_enum.dart';

/// The effects under way. Written on the notes' path: adding one wakes the
/// layer that draws them, which sleeps while there are none.
class NoteEffectsStore extends ChangeNotifier {
  static const most = 32;

  final Stopwatch clock = Stopwatch();
  final List<NoteEffectItemStore> effects = [];
  Map<NoteEffectEnum, FragmentShader> _shaders = const {};
  bool _enabled = true;

  /// The style picked, drawn for every note but a wrong one.
  NoteEffectEnum style = NoteEffectEnum.glow;

  double get now => clock.elapsedMicroseconds / 1e6;

  /// Empty until they are loaded: nothing is drawn.
  Map<NoteEffectEnum, FragmentShader> get shaders => _shaders;

  set shaders(Map<NoteEffectEnum, FragmentShader> value) {
    _shaders = value;
    notifyListeners();
  }

  bool get enabled => _enabled;

  set enabled(bool value) {
    _enabled = value;
    effects.clear();
    notifyListeners();
  }

  void played() => notifyListeners();

  @override
  void dispose() {
    for (final shader in _shaders.values) {
      shader.dispose();
    }

    super.dispose();
  }
}

class NoteEffectItemStore {
  NoteEffectItemStore({
    required this.effect,
    required this.note,
    required this.part,
    required this.strength,
    required this.start,
    required this.sound,
  });

  final NoteEffectEnum effect;
  final int note;

  /// The song's instrument that played it, null for the player.
  final String? part;
  final double strength;
  final double start;

  /// What its channel sounded like as it was struck.
  final SoundCharacterEntity sound;
  double? end;

  bool over(double now) {
    final end = this.end;

    final fade = sound.afterRelease;

    return end != null && now - end > fade && now - start > fade;
  }
}
