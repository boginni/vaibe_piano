import 'package:flutter/services.dart';

abstract final class ComputerKeyboardMap {
  static const pedal = PhysicalKeyboardKey.space;
  static const metronome = PhysicalKeyboardKey.keyM;

  static final Map<PhysicalKeyboardKey, int> notes = {
    PhysicalKeyboardKey.keyA: 60,
    PhysicalKeyboardKey.keyW: 61,
    PhysicalKeyboardKey.keyS: 62,
    PhysicalKeyboardKey.keyE: 63,
    PhysicalKeyboardKey.keyD: 64,
    PhysicalKeyboardKey.keyF: 65,
    PhysicalKeyboardKey.keyT: 66,
    PhysicalKeyboardKey.keyG: 67,
    PhysicalKeyboardKey.keyY: 68,
    PhysicalKeyboardKey.keyH: 69,
    PhysicalKeyboardKey.keyU: 70,
    PhysicalKeyboardKey.keyJ: 71,
    PhysicalKeyboardKey.keyK: 72,
    PhysicalKeyboardKey.keyO: 73,
    PhysicalKeyboardKey.keyL: 74,
    PhysicalKeyboardKey.keyP: 75,
    PhysicalKeyboardKey.semicolon: 76,
  };
}
