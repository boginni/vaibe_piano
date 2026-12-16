import 'package:flutter/material.dart';

import '../../../domain/dto/entities/play_along/note_hand_enum.dart';

@immutable
class InstrumentColors extends ThemeExtension<InstrumentColors> {
  const InstrumentColors(this.colors);

  static const light = InstrumentColors([
    Color(0xFF1F6FD1),
    Color(0xFFE0700B),
    Color(0xFF2B9653),
    Color(0xFF9A3FC0),
    Color(0xFFD1344A),
    Color(0xFF0E95A3),
    Color(0xFFB38600),
    Color(0xFFCC3D93),
  ]);

  static const dark = InstrumentColors([
    Color(0xFF6EA8F5),
    Color(0xFFFFA552),
    Color(0xFF6BD08F),
    Color(0xFFC88BEB),
    Color(0xFFFF7A8A),
    Color(0xFF4FD3DF),
    Color(0xFFF2C94C),
    Color(0xFFF58CC6),
  ]);

  final List<Color> colors;

  Color of(int index) => colors[index % colors.length];

  /// The instrument's color for a hand: a lighter tint for the right, a
  /// deeper shade for the left, as is for a one-staff part.
  Color ofHand(int index, NoteHandEnum hand) {
    final color = HSLColor.fromColor(of(index));
    final shift = switch (hand) {
      NoteHandEnum.either => 0.0,
      NoteHandEnum.right => 0.12,
      NoteHandEnum.left => -0.12,
    };

    return color
        .withLightness((color.lightness + shift).clamp(0.15, 0.9))
        .toColor();
  }

  @override
  InstrumentColors copyWith({List<Color>? colors}) =>
      InstrumentColors(colors ?? this.colors);

  @override
  InstrumentColors lerp(InstrumentColors? other, double t) {
    if (other == null) {
      return this;
    }

    return InstrumentColors([
      for (var i = 0; i < colors.length; i++)
        Color.lerp(colors[i], other.of(i), t)!,
    ]);
  }
}
