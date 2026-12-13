import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/failure_extensions.dart';

class AccountFailureComponent extends StatelessWidget {
  const AccountFailureComponent({super.key, required this.failure});

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    return Text(
      failure.message(context),
      style: context.textTheme.bodyMedium?.copyWith(
        color: context.colorScheme.error,
      ),
    );
  }
}
