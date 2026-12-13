import 'package:flutter/material.dart';

final class PracticeInstrumentRecord {
  const PracticeInstrumentRecord({
    required this.name,
    this.sound,
    required this.color,
    required this.isYours,
    this.below,
  });

  final String name;
  final String? sound;
  final Color color;
  final bool isYours;
  final Widget? below;
}
