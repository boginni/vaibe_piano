import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sandbox_auth_adapter/sandbox_auth_adapter.dart';
import 'package:vaibe_piano/src/ui/auth/sandbox/app_sandbox_message_component.dart';
import 'package:vaibe_piano/src/ui/auth/sandbox/sandbox_messages_controller.dart';
import 'package:vaibe_piano/src/ui/auth/sandbox/sandbox_messages_store.dart';

void main() {
  testWidgets('given a page waiting for a code '
      'when the server would email one, then another '
      'then the latest shows, and no other kind of email', (tester) async {
    final inbox = SandboxMessagesController(store: SandboxMessagesStore());
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppL10n.localizationsDelegates,
        supportedLocales: AppL10n.supportedLocales,
        home: Material(
          child: AppSandboxMessageComponent(
            store: inbox.store,
            kind: SandboxMessageKindEnum.oneTimeCode,
          ),
        ),
      ),
    );
    void send(SandboxMessageKindEnum kind, String code) => inbox.receive(
      SandboxMessageEntity(kind: kind, destination: 'a@b.c', code: code),
    );

    send(SandboxMessageKindEnum.emailVerification, 'link');
    await tester.pump();
    expect(find.byType(Card), findsNothing);

    send(SandboxMessageKindEnum.oneTimeCode, '111111');
    send(SandboxMessageKindEnum.oneTimeCode, '222222');
    await tester.pump();
    expect(find.text('Your code is 222222'), findsOneWidget);
    expect(find.text('Your code is 111111'), findsNothing);
  });
}
