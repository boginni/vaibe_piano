import 'package:flutter/material.dart';

class FallingNoteRecord {
  const FallingNoteRecord({
    required this.note,
    required this.start,
    required this.end,
    required this.color,
    this.label,
    this.faded = false,
  });

  final int note;
  final double start;
  final double? end;
  final Color color;
  final String? label;
  final bool faded;
}
