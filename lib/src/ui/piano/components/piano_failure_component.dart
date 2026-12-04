import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/failure_extensions.dart';

class PianoFailureComponent extends StatelessWidget {
  const PianoFailureComponent({super.key, required this.failure});

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: SelectableText(
        failure.message(context),
        textAlign: TextAlign.center,
        style: TextStyle(color: context.colorScheme.error),
      ),
    );
  }
}
