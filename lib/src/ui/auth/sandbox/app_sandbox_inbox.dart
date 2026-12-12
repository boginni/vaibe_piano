import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart' hide ShellRoute;
import 'package:sandbox_auth_adapter/sandbox_auth_adapter.dart';

import '../routes/auth_action_route.dart';

class AppSandboxInbox extends StatelessWidget {
  const AppSandboxInbox({
    super.key,
    required this.controller,
    required this.router,
    required this.child,
  });

  final SandboxInboxController controller;
  final GoRouter router;
  final Widget child;

  // Pushed, not replaced: two links share one path and need two pages.
  void _openLink(SandboxMessageEntity message) {
    final AppRoute link = AuthActionRoute(
      isEmailVerification:
          message.kind == SandboxMessageKindEnum.emailVerification,
      code: message.code,
    );

    router.push(link.toPath());
  }

  SandboxInboxTextsEntity _textsOf(BuildContext context) {
    final l10n = context.l10n;

    return SandboxInboxTextsEntity(
      sandboxInbox: l10n.sandbox_inbox,
      noMessagesYet: l10n.no_messages_yet,
      messageKind: (kind) => switch (kind) {
        SandboxMessageKindEnum.emailVerification => l10n.verify_your_email,
        SandboxMessageKindEnum.passwordReset => l10n.create_a_new_password,
        SandboxMessageKindEnum.oneTimeCode => l10n.code,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SandboxInboxOverlayView(
      controller: controller,
      textsOf: _textsOf,
      onOpenLink: _openLink,
      child: child,
    );
  }
}
