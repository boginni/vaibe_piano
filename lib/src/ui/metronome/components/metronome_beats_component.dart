import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';

class MetronomeBeatsComponent extends StatelessWidget {
  const MetronomeBeatsComponent({
    super.key,
    required this.beatsPerBar,
    required this.currentBeat,
  });

  final int beatsPerBar;
  final int? currentBeat;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < beatsPerBar; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Icon(
              Icons.circle,
              size: i == 0 ? 14 : 10,
              color: i == currentBeat
                  ? context.colorScheme.primary
                  : context.colorScheme.outlineVariant,
            ),
          ),
      ],
    );
  }
}
