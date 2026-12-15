import 'package:flutter/foundation.dart';
import 'package:sandbox_auth_adapter/sandbox_auth_adapter.dart';

class SandboxMessagesStore extends ChangeNotifier {
  SandboxMessagesStore();

  List<SandboxMessageEntity> _messages = const [];

  List<SandboxMessageEntity> get messages => _messages;

  set messages(List<SandboxMessageEntity> value) {
    _messages = value;
    notifyListeners();
  }
}
