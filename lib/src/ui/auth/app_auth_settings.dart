import 'package:feature_auth/feature_auth.dart';
import 'package:sandbox_auth_adapter/sandbox_auth_adapter.dart';

import '../app/extensions/auth_texts_extensions.dart';
import 'app_auth_navigator.dart';
import 'sandbox/app_sandbox_message_component.dart';
import 'sandbox/sandbox_messages_controller.dart';

class AppAuthSettings extends AuthViewSettings {
  AppAuthSettings({super.headerBuilder})
    : super(
        textsOf: (context) {
          return context.authTexts;
        },
        navigator: const AppAuthNavigator(),
      );

  /// For a page that waits on an email: the sandbox sends none, so it is
  /// shown on the page itself.
  AppAuthSettings.withEmail(
    SandboxMessagesController messages,
    SandboxMessageKindEnum kind,
  ) : this(
        headerBuilder: (context) {
          return AppSandboxMessageComponent(store: messages.store, kind: kind);
        },
      );
}
