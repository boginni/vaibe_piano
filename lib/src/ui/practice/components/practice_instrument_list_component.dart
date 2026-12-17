import 'package:flutter/material.dart';

import 'records/practice_instrument_record.dart';

class PracticeInstrumentListComponent extends StatelessWidget {
  const PracticeInstrumentListComponent({
    super.key,
    required this.instruments,
    required this.onToggle,
  });

  final List<PracticeInstrumentRecord> instruments;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < instruments.length; i++)
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: instruments[i].color, width: 3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CheckboxListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.only(left: 12),
                  activeColor: instruments[i].color,
                  title: Text(instruments[i].name),
                  subtitle: instruments[i].sound == null
                      ? null
                      : Text(instruments[i].sound!),
                  value: instruments[i].isYours,
                  onChanged: (_) => onToggle(i),
                ),
                if (instruments[i].below != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 0, 8),
                    child: instruments[i].below,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
