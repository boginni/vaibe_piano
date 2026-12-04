import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class PianoLoadingComponent extends StatelessWidget {
  const PianoLoadingComponent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        const CircularProgressIndicator(),
        Text(context.l10n.loading_instruments),
      ],
    );
  }
}
