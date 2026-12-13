import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';
import 'microphone_pitch_explanation_component.dart';

class MicrophonePitchRuleComponent extends StatelessWidget {
  const MicrophonePitchRuleComponent({
    super.key,
    required this.label,
    required this.value,
    required this.explanation,
    required this.slider,
  });

  final String label;
  final String value;
  final String explanation;
  final Widget slider;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label, style: context.textTheme.labelLarge),
              ),
              Text(value, style: context.textTheme.labelLarge),
            ],
          ),
          MicrophonePitchExplanationComponent(explanation),
          SliderTheme(
            data: const SliderThemeData(
              padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            ),
            child: slider,
          ),
        ],
      ),
    );
  }
}
