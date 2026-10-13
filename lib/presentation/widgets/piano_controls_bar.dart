import 'package:flutter/material.dart';

import '../../domain/entities/piano_control.dart';
import '../controllers/piano_controller.dart';

/// Sliders for the piano's volume and sound shaping. They follow the knobs
/// and wheels of a connected MIDI keyboard.
class PianoControlsBar extends StatelessWidget {
  const PianoControlsBar({super.key, required this.controller});

  final PianoController controller;

  static String _controlName(PianoControl control) => switch (control) {
    .volume => 'Volume',
    .cutoff => 'Cutoff',
    .resonance => 'Resonance',
    .attack => 'Attack',
    .chorus => 'Chorus',
    .delay => 'Delay',
    .reverb => 'Reverb',
    .modulation => 'Modulation',
  };

  @override
  Widget build(BuildContext context) {
    final ready = controller.status == InstrumentStatus.ready;
    double value(PianoControl control) => controller.controls[control]!;

    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final control in PianoControl.values)
          _LabelledSlider(
            label: control == .volume
                ? 'Volume ${(PianoControl.volumeGain(value(control)) * 100).round()}%'
                : _controlName(control),
            value: value(control),
            onChanged: ready
                ? (value) => controller.setControl(control, value)
                : null,
          ),
        _LabelledSlider(
          label: 'Pitch bend',
          min: -1,
          value: controller.pitchBend,
          onChanged: ready ? controller.setPitchBend : null,
          // Like the wheel on a keyboard, it springs back when let go.
          onChangeEnd: (_) => controller.setPitchBend(0),
        ),
      ],
    );
  }
}

class _LabelledSlider extends StatelessWidget {
  const _LabelledSlider({
    required this.label,
    required this.value,
    required this.onChanged,
    this.onChangeEnd,
    this.min = 0,
  });

  final String label;
  final double value;
  final double min;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: 132,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Slider(
            min: min,
            value: value.clamp(min, 1.0),
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
        ],
      ),
    );
  }
}
