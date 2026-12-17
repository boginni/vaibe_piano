import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sound/sound_control_enum.dart';
import 'sound_control_row_component.dart';
import 'sound_pitch_bend_component.dart';

class SoundControlsComponent extends StatelessWidget {
  const SoundControlsComponent({
    super.key,
    required this.controls,
    required this.pitchBend,
    required this.onControl,
    required this.onPitchBend,
  });

  final Map<SoundControlEnum, double> controls;
  final double pitchBend;

  final void Function(SoundControlEnum control, double value)? onControl;
  final ValueChanged<double>? onPitchBend;

  double _valueOf(SoundControlEnum control) =>
      controls[control] ?? control.initial;

  @override
  Widget build(BuildContext context) {
    final controlsButVolume = SoundControlEnum.values.where(
      (control) => control != SoundControlEnum.volume,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        SoundControlRowComponent(
          control: SoundControlEnum.volume,
          value: _valueOf(SoundControlEnum.volume),
          onControl: onControl,
        ),
        const Divider(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 4,
                children: [
                  for (final control in controlsButVolume)
                    SoundControlRowComponent(
                      control: control,
                      value: _valueOf(control),
                      onControl: onControl,
                    ),
                ],
              ),
            ),
            SoundPitchBendComponent(value: pitchBend, onChanged: onPitchBend),
          ],
        ),
      ],
    );
  }
}
