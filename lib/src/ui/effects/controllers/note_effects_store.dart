import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/play_along/note_hand_enum.dart';
import '../../../domain/dto/entities/settings/note_effect_pace_enum.dart';
import '../../../domain/dto/entities/sound/sound_character_entity.dart';
import 'note_effect_enum.dart';

/// The effects under way. Written on the notes' path: adding one wakes the
/// layer that draws them, which sleeps while there are none.
class NoteEffectsStore extends ChangeNotifier {
  static const most = 32;

  final Stopwatch clock = Stopwatch();
  final List<NoteEffectItemStore> effects = [];

  /// The shaders free for a new effect, [most] of each style, made once they
  /// load. Each effect draws with one of its own: on the web a frame's draws
  /// read their shader's values once it is rendered, so a shared one drew
  /// every note with the last note's time.
  Map<NoteEffectEnum, List<FragmentShader>> _freeShaders = const {};
  bool _enabled = true;

  /// The style picked, drawn for every note but a wrong one.
  NoteEffectEnum style = NoteEffectEnum.glow;

  NoteEffectPaceEnum pace = NoteEffectPaceEnum.together;

  double get now => clock.elapsedMicroseconds / 1e6;

  /// False until they are loaded: nothing is drawn.
  bool get hasShaders => _freeShaders.isNotEmpty;

  void useShaders(Map<NoteEffectEnum, List<FragmentShader>> shaders) {
    _freeShaders = shaders;
    notifyListeners();
  }

  /// A shader for a new effect of [effect], none once all are drawing.
  FragmentShader? takeShader(NoteEffectEnum effect) {
    final free = _freeShaders[effect];

    return free == null || free.isEmpty ? null : free.removeLast();
  }

  /// Ends the effects that are over, freeing their shaders.
  void removeOver(double now) => effects.removeWhere((effect) {
    final isOver = effect.over(now);

    if (isOver) {
      _freeShaders[effect.effect]?.addAll([?effect.shader]);
    }

    return isOver;
  });

  void removeOldest() => _freeShaders[effects.first.effect]?.addAll([
    ?effects.removeAt(0).shader,
  ]);

  bool get enabled => _enabled;

  set enabled(bool value) {
    _enabled = value;

    for (final effect in effects) {
      _freeShaders[effect.effect]?.addAll([?effect.shader]);
    }

    effects.clear();
    notifyListeners();
  }

  void played() => notifyListeners();

  @override
  void dispose() {
    for (final effect in effects) {
      effect.shader?.dispose();
    }

    for (final shaders in _freeShaders.values) {
      for (final shader in shaders) {
        shader.dispose();
      }
    }

    super.dispose();
  }
}

class NoteEffectItemStore {
  NoteEffectItemStore({
    required this.effect,
    required this.note,
    required this.part,
    required this.hand,
    required this.strength,
    required this.start,
    required this.sound,
    required this.shader,
  });

  final NoteEffectEnum effect;

  /// Its own, set to its values as it is drawn; none before they load.
  final FragmentShader? shader;
  final int note;

  /// The song's instrument that played it, null for the player.
  final String? part;

  /// Drawn as the style's left-hand sibling when [NoteHandEnum.left].
  final NoteHandEnum hand;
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
