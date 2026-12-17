import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/account/account_entity.dart';
import '../../app/extensions/context_extensions.dart';

class AccountSuccessComponent extends StatelessWidget {
  const AccountSuccessComponent({
    super.key,
    required this.account,
    required this.onSignIn,
    required this.onCreateAccount,
    required this.onSignOut,
  });

  final AccountEntity account;
  final VoidCallback onSignIn;
  final VoidCallback onCreateAccount;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final name = account.displayName.isNotEmpty
        ? account.displayName
        : account.email;
    final title = account.isGuest ? l10n.guest : name;

    final isEmailFine = account.isEmailVerified || account.email.isEmpty;
    final emailLine = name == account.email ? '' : account.email;
    var subtitle = '${account.email} · ${l10n.email_not_verified}';

    if (account.isGuest) {
      subtitle = l10n.using_the_app_without_an_account;
    } else if (isEmailFine) {
      subtitle = emailLine;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          spacing: 12,
          children: [
            CircleAvatar(
              child: Icon(
                account.isGuest ? Icons.person_outline : Icons.person,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleSmall,
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: [
            if (account.isGuest) ...[
              TextButton(onPressed: onSignIn, child: Text(l10n.sign_in)),
              FilledButton.tonal(
                onPressed: onCreateAccount,
                child: Text(l10n.create_account),
              ),
            ] else
              OutlinedButton(
                onPressed: onSignOut,
                child: Text(l10n.sign_out),
              ),
          ],
        ),
      ],
    );
  }
}
