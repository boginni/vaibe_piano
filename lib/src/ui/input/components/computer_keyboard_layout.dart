import 'package:flutter/services.dart';

class ComputerKeyboardLayout {
  const ComputerKeyboardLayout({
    this.pedal = PhysicalKeyboardKey.space,
    this.metronome = PhysicalKeyboardKey.keyM,
  });

  final PhysicalKeyboardKey pedal;
  final PhysicalKeyboardKey metronome;

  int? noteOf(PhysicalKeyboardKey keyboardKey) => switch (keyboardKey) {
    PhysicalKeyboardKey.keyA => 60,
    PhysicalKeyboardKey.keyW => 61,
    PhysicalKeyboardKey.keyS => 62,
    PhysicalKeyboardKey.keyE => 63,
    PhysicalKeyboardKey.keyD => 64,
    PhysicalKeyboardKey.keyF => 65,
    PhysicalKeyboardKey.keyT => 66,
    PhysicalKeyboardKey.keyG => 67,
    PhysicalKeyboardKey.keyY => 68,
    PhysicalKeyboardKey.keyH => 69,
    PhysicalKeyboardKey.keyU => 70,
    PhysicalKeyboardKey.keyJ => 71,
    PhysicalKeyboardKey.keyK => 72,
    PhysicalKeyboardKey.keyO => 73,
    PhysicalKeyboardKey.keyL => 74,
    PhysicalKeyboardKey.keyP => 75,
    PhysicalKeyboardKey.semicolon => 76,
    _ => null,
  };
}
