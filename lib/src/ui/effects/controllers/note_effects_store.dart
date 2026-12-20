import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/play_along/note_hand_enum.dart';
import '../../../domain/dto/entities/settings/note_effect_pace_enum.dart';
import '../../../domain/dto/entities/sound/sound_character_entity.dart';
import 'note_effect_enum.dart';

class NoteEffectsStore extends ChangeNotifier {
  static const most = 32;

  final Stopwatch clock = Stopwatch();
  final List<NoteEffectItemStore> effects = [];

  /// The free [FragmentShader]s for new effects, each effect taking its own.
  ///
  /// QUIRK: on the web, a shared one drew every note with the last note's time.
  Map<NoteEffectEnum, List<FragmentShader>> _freeShaders = const {};
  bool _enabled = true;

  NoteEffectEnum style = NoteEffectEnum.glow;

  NoteEffectPaceEnum pace = NoteEffectPaceEnum.together;

  double get now => clock.elapsedMicroseconds / 1e6;

  bool get hasShaders => _freeShaders.isNotEmpty;

  void useShaders(Map<NoteEffectEnum, List<FragmentShader>> shaders) {
    _freeShaders = shaders;
    notifyListeners();
  }

  FragmentShader? takeShader(NoteEffectEnum effect) {
    final free = _freeShaders[effect];

    return free == null || free.isEmpty ? null : free.removeLast();
  }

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

  set enabled(bool isEnabled) {
    _enabled = isEnabled;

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

  final FragmentShader? shader;
  final int note;

  final String? part;

  final NoteHandEnum hand;
  final double strength;
  final double start;

  final SoundCharacterEntity sound;
  double? end;

  bool over(double now) {
    final end = this.end;

    final fade = sound.afterRelease;

    return end != null && now - end > fade && now - start > fade;
  }
}
