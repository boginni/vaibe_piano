import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart' hide ShellRoute;
import 'package:sandbox_auth_adapter/sandbox_auth_adapter.dart';

import '../../app/extensions/context_extensions.dart';
import '../routes/auth_action_route.dart';
import 'sandbox_messages_store.dart';

/// The latest email of a kind the offline auth server would have sent.
class AppSandboxMessageComponent extends StatelessWidget {
  const AppSandboxMessageComponent({
    super.key,
    required this.store,
    required this.kind,
  });

  final SandboxMessagesStore store;
  final SandboxMessageKindEnum kind;

  /// Pushed, not replaced: two links share one path and need two pages.
  void _openLink(BuildContext context, SandboxMessageEntity message) {
    final AppRoute link = AuthActionRoute(
      isEmailVerification:
          message.kind == SandboxMessageKindEnum.emailVerification,
      code: message.code,
    );

    GoRouter.of(context).push(link.toPath());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final message = store.messages
            .where((message) => message.kind == kind)
            .firstOrNull;

        if (message == null) {
          return const SizedBox.shrink();
        }

        return Card.outlined(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Text(
                  l10n.accounts_are_offline_for_now_so_this_is_the_email_you_would_get,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                switch (kind) {
                  SandboxMessageKindEnum.oneTimeCode => SelectableText(
                    l10n.your_code_is_x(message.code),
                    style: context.textTheme.titleMedium,
                  ),
                  SandboxMessageKindEnum.emailVerification =>
                    FilledButton.tonal(
                      onPressed: () => _openLink(context, message),
                      child: Text(l10n.verify_your_email),
                    ),
                  SandboxMessageKindEnum.passwordReset => FilledButton.tonal(
                    onPressed: () => _openLink(context, message),
                    child: Text(l10n.create_a_new_password),
                  ),
                },
              ],
            ),
          ),
        );
      },
    );
  }
}
