import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/piano_control.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/piano_control_extensions.dart';

// The sliders follow the knobs and wheels of a connected MIDI keyboard.
class PianoControlsComponent extends StatelessWidget {
  const PianoControlsComponent({
    super.key,
    required this.controls,
    required this.pitchBend,
    required this.onControl,
    required this.onPitchBend,
  });

  final Map<PianoControl, double> controls;
  final double pitchBend;

  // Null while the piano is not ready.
  final void Function(PianoControl control, double value)? onControl;
  final ValueChanged<double>? onPitchBend;

  @override
  Widget build(BuildContext context) {
    final onControl = this.onControl;
    final onPitchBend = this.onPitchBend;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final control in PianoControl.values)
          _LabelledSlider(
            label: control.label(
              context,
              controls[control] ?? control.initial,
            ),
            value: controls[control] ?? control.initial,
            max: control.max,
            onChanged: onControl == null
                ? null
                : (value) => onControl(control, value),
          ),
        _LabelledSlider(
          label: context.l10n.pitch_bend,
          min: -1,
          value: pitchBend,
          onChanged: onPitchBend,
          // Like the wheel on a keyboard, it springs back when let go.
          onChangeEnd: onPitchBend == null ? null : (_) => onPitchBend(0),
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
    this.max = 1,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 132,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: context.textTheme.labelMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          Slider(
            min: min,
            max: max,
            value: value.clamp(min, max),
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
        ],
      ),
    );
  }
}
