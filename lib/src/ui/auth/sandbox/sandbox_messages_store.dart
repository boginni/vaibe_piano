import 'package:flutter/foundation.dart';
import 'package:feature_auth_sandbox/feature_auth_sandbox.dart';

class SandboxMessagesStore extends ChangeNotifier {
  SandboxMessagesStore();

  List<SandboxMessageEntity> _messages = const [];

  List<SandboxMessageEntity> get messages => _messages;

  set messages(List<SandboxMessageEntity> newMessages) {
    _messages = newMessages;
    notifyListeners();
  }
}
