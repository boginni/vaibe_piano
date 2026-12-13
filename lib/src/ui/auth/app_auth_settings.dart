import 'package:feature_auth/feature_auth.dart';
import 'package:sandbox_auth_adapter/sandbox_auth_adapter.dart';

import 'app_auth_navigator.dart';
import 'app_auth_texts.dart';
import 'sandbox/app_sandbox_message_component.dart';

abstract final class AppAuthSettings {
  static const view = AuthViewSettings(
    textsOf: AppAuthTexts.of,
    navigator: AppAuthNavigator(),
  );

  /// For a page that waits on an email: the sandbox sends none, so it is
  /// shown on the page itself.
  static AuthViewSettings withEmail(
    SandboxInboxController inbox,
    SandboxMessageKindEnum kind,
  ) => AuthViewSettings(
    textsOf: AppAuthTexts.of,
    navigator: const AppAuthNavigator(),
    headerBuilder: (context) {
      return AppSandboxMessageComponent(store: inbox.store, kind: kind);
    },
  );

  static const destinationResolver = AuthDestinationResolver(
    requiresVerifiedEmail: true,
  );
}
