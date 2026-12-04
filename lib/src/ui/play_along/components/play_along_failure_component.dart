import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/failure_extensions.dart';

class PlayAlongFailureComponent extends StatelessWidget {
  const PlayAlongFailureComponent({
    super.key,
    required this.failure,
    required this.onClose,
  });

  final Failure failure;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            failure.message(context),
            style: context.textTheme.bodyLarge?.copyWith(
              color: context.colorScheme.error,
            ),
          ),
        ),
        IconButton(
          tooltip: context.l10n.close,
          onPressed: onClose,
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }
}
