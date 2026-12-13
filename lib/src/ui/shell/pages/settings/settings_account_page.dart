import 'package:flutter/material.dart';

import 'package:custom_go_router/custom_go_router.dart';

import '../../../account/components/account_failure_component.dart';
import '../../../account/components/account_loading_component.dart';
import '../../../account/components/account_success_component.dart';
import '../../../account/controllers/account_store.dart';
import '../../../auth/routes/sign_in_route.dart';
import '../../../auth/routes/sign_up_route.dart';
import '../../controllers/shell_controller.dart';

class SettingsAccountPage extends StatelessWidget {
  const SettingsAccountPage({
    super.key,
    required this.controller,
    required this.onOpenRoute,
  });

  final ShellController controller;

  final ValueChanged<AppRoute> onOpenRoute;

  @override
  Widget build(BuildContext context) {
    final account = controller.accountController;

    return ValueListenableBuilder(
      valueListenable: account.store,
      builder: (context, state, child) {
        return switch (state) {
          AccountStoreInitialState() => const SizedBox.shrink(),
          AccountStoreLoadingState() => const AccountLoadingComponent(),
          AccountStoreFailureState(:final failure) => AccountFailureComponent(
            failure: failure,
          ),
          AccountStoreSuccessState(account: final signedIn) =>
            AccountSuccessComponent(
              account: signedIn,
              onSignIn: () {
                onOpenRoute(SignInRoute());
              },
              onCreateAccount: () {
                onOpenRoute(SignUpRoute(isUpgradingGuest: signedIn.isGuest));
              },
              onSignOut: account.signOut,
            ),
        };
      },
    );
  }
}
