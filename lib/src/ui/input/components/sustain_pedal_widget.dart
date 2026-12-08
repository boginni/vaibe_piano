import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class SustainPedalWidget extends StatelessWidget {
  const SustainPedalWidget({super.key, required this.pressed});

  final bool pressed;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: pressed ? 1 : 0.35,
      duration: const Duration(milliseconds: 80),
      child: Chip(label: Text(context.l10n.sustain)),
    );
  }
}
