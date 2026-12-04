import 'package:flutter/material.dart';

import '../../domain/entities/instrument.dart';
import '../controllers/piano_controller.dart';

/// Shows what the keys play and lets the user pick another instrument,
/// grouped by family.
class InstrumentMenu extends StatelessWidget {
  const InstrumentMenu({super.key, required this.controller});

  final PianoController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = controller.instrument;
    final ready = controller.status == InstrumentStatus.ready;

    // Families in the order their first instrument appears.
    final families = <String, List<Instrument>>{};
    for (final instrument in controller.instruments) {
      families.putIfAbsent(instrument.family, () => []).add(instrument);
    }

    return MenuAnchor(
      menuChildren: [
        for (final MapEntry(key: family, value: members) in families.entries)
          SubmenuButton(
            leadingIcon: Icon(
              Icons.check,
              size: 18,
              color: members.contains(current) ? null : Colors.transparent,
            ),
            menuChildren: [
              for (final instrument in members)
                MenuItemButton(
                  leadingIcon: Icon(
                    Icons.check,
                    size: 18,
                    color: instrument == current ? null : Colors.transparent,
                  ),
                  onPressed: () => controller.selectInstrument(instrument),
                  child: Text(instrument.name),
                ),
            ],
            child: Text(family),
          ),
      ],
      builder: (context, menu, _) => InkWell(
        borderRadius: BorderRadius.circular(4),
        onTap: ready && controller.instruments.length > 1
            ? () => menu.isOpen ? menu.close() : menu.open()
            : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (controller.switchingInstrument)
                const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Icon(
                  Icons.piano,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: Text(
                  current?.name ?? 'Instrument',
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              const Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
      ),
    );
  }
}
