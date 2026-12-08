import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sound_control_enum.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/sound_control_extensions.dart';

// The sliders follow the knobs and wheels of a connected MIDI keyboard.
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

  // Null while no sound is ready.
  final void Function(SoundControlEnum control, double value)? onControl;
  final ValueChanged<double>? onPitchBend;

  @override
  Widget build(BuildContext context) {
    final onControl = this.onControl;
    final onPitchBend = this.onPitchBend;
    Widget row(SoundControlEnum control) => _ControlRow(
      label: control.label(context, controls[control] ?? control.initial),
      explanation: control.explanation(context),
      value: controls[control] ?? control.initial,
      max: control.max,
      onChanged: onControl == null
          ? null
          : (value) => onControl(control, value),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        row(SoundControlEnum.volume),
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
                  for (final control in SoundControlEnum.values)
                    if (control != SoundControlEnum.volume) row(control),
                ],
              ),
            ),
            _PitchBend(value: pitchBend, onChanged: onPitchBend),
          ],
        ),
      ],
    );
  }
}

class _ControlRow extends StatelessWidget {
  const _ControlRow({
    required this.label,
    required this.explanation,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final String explanation;
  final double value;
  final double max;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.textTheme.labelLarge),
        Text(
          explanation,
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        SliderTheme(
          data: const SliderThemeData(
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          ),
          child: Slider(
            max: max,
            value: value.clamp(0, max),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

// Upright, as the wheel on a keyboard; like it, it springs back when let go.
class _PitchBend extends StatelessWidget {
  const _PitchBend({required this.value, required this.onChanged});

  final double value;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return SizedBox(
      width: 96,
      child: Column(
        spacing: 4,
        children: [
          Text(
            context.l10n.pitch_bend,
            style: context.textTheme.labelLarge,
            textAlign: TextAlign.center,
          ),
          SizedBox(
            height: 300,
            child: RotatedBox(
              quarterTurns: 3,
              child: Slider(
                min: -1,
                value: value.clamp(-1, 1),
                onChanged: onChanged,
                onChangeEnd: onChanged == null ? null : (_) => onChanged(0),
              ),
            ),
          ),
          Text(
            context.l10n.bends_every_note_springs_back_when_let_go,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
