import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:sandbox_auth_adapter/sandbox_auth_adapter.dart';

import '../../app/app_dependencies.dart';
import '../app_auth_settings.dart';

class EmailVerificationRouteConfig extends AppRouteConfig {
  static const basePath = 'email-verification';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return EmailVerificationRoute(code: params['code']);
  }
}

class EmailVerificationRoute extends AppRoute {
  EmailVerificationRoute({this.code});

  final String? code;

  late final store = EmailVerificationStore();

  /// Opened from the email's link, there is nothing left to offer.
  bool get isWaitingForEmail => code == null;

  @override
  String toPath() => Uri(
    path: '/${EmailVerificationRouteConfig.basePath}',
    queryParameters: code == null ? null : {'code': code},
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return EmailVerificationView(
      controller: EmailVerificationController(
        AppDependencies.get(),
        store: store,
        code: code,
      ),
      settings: isWaitingForEmail
          ? AppAuthSettings.withEmail(
              AppDependencies.get(),
              SandboxMessageKindEnum.emailVerification,
            )
          : AppAuthSettings.view,
    );
  }
}
