import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sound/sound_control_enum.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/sound_control_extensions.dart';

class SoundControlRowComponent extends StatelessWidget {
  const SoundControlRowComponent({
    super.key,
    required this.control,
    required this.value,
    required this.onControl,
  });

  final SoundControlEnum control;
  final double value;
  final void Function(SoundControlEnum control, double value)? onControl;

  @override
  Widget build(BuildContext context) {
    final onControl = this.onControl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          control.label(context, value),
          style: context.textTheme.labelLarge,
        ),
        Text(
          control.explanation(context),
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        SliderTheme(
          data: const SliderThemeData(
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          ),
          child: Slider(
            max: control.max,
            value: value.clamp(0, control.max),
            onChanged: onControl == null
                ? null
                : (value) => onControl(control, value),
          ),
        ),
      ],
    );
  }
}
