import 'package:flutter/material.dart';

// The song's instruments, each in its color, ticked when you play it, with
// what goes under one (the hands).
class PracticeInstrumentListComponent extends StatelessWidget {
  const PracticeInstrumentListComponent({
    super.key,
    required this.instruments,
    required this.onToggle,
  });

  final List<
    ({String name, String? sound, Color color, bool yours, Widget? below})
  >
  instruments;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, instrument) in instruments.indexed)
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: instrument.color, width: 3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CheckboxListTile(
                dense: true,
                contentPadding: const EdgeInsets.only(left: 12),
                activeColor: instrument.color,
                title: Text(instrument.name),
                subtitle: instrument.sound == null
                    ? null
                    : Text(instrument.sound!),
                value: instrument.yours,
                onChanged: (_) => onToggle(i),
              ),
              if (instrument.below case final below?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 0, 8),
                  child: below,
                ),
            ],
          ),
        ),
    ],
  );
}
