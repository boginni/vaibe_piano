import 'package:sandbox_auth_adapter/sandbox_auth_adapter.dart';

import 'sandbox_messages_store.dart';

class SandboxMessagesController {
  const SandboxMessagesController({required this.store});

  final SandboxMessagesStore store;

  void receive(SandboxMessageEntity message) {
    store.messages = [message, ...store.messages];
  }
}
