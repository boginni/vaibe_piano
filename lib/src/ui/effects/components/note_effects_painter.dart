import 'package:flutter/material.dart';

import '../../../domain/dto/entities/play_along/note_hand_enum.dart';
import 'note_effects_widget.dart';

class NoteEffectsPainter extends CustomPainter {
  NoteEffectsPainter(
    this.widget, {
    required super.repaint,
    required this.blend,
  });

  final NoteEffectsWidget widget;

  /// QUIRK: light adds up in the dark; on white it wouldn't show.
  final BlendMode blend;

  @override
  void paint(Canvas canvas, Size size) {
    final store = widget.store;
    final now = store.now;
    final pace = store.pace;

    final extent = widget.extent;

    for (final effect in store.effects) {
      final shader = effect.shader;
      final center = widget.place(effect.note, size);

      if (shader == null || center == null) {
        continue;
      }

      final end = effect.end;
      final color = widget.color(effect);
      final sound = effect.sound;

      shader
        ..setFloat(0, extent)
        ..setFloat(1, extent)
        ..setFloat(2, (now - effect.start) * pace.rateOf(effect.note))
        ..setFloat(3, end == null ? -1 : now - end)
        ..setFloat(4, effect.strength)
        ..setFloat(5, color.r)
        ..setFloat(6, color.g)
        ..setFloat(7, color.b)
        ..setFloat(8, color.a)
        ..setFloat(9, sound.reverb)
        ..setFloat(10, sound.resonance)
        ..setFloat(11, sound.sustain)
        ..setFloat(12, sound.afterRelease)
        ..setFloat(13, sound.brightness)
        ..setFloat(14, sound.wobble)
        ..setFloat(15, pace.seedOf(effect.note))
        ..setFloat(16, effect.hand == NoteHandEnum.left ? 1 : 0);

      canvas
        ..save()
        ..translate(center.dx - extent / 2, center.dy - extent / 2)
        ..drawRect(
          Offset.zero & Size.square(extent),
          Paint()
            ..shader = shader
            ..blendMode = blend,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(NoteEffectsPainter old) =>
      old.widget != widget || old.blend != blend;
}
