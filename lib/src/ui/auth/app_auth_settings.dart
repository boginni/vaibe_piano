import 'package:feature_auth/feature_auth.dart';

import 'app_auth_navigator.dart';
import 'app_auth_texts.dart';

abstract final class AppAuthSettings {
  static const view = AuthViewSettings(
    textsOf: AppAuthTexts.of,
    navigator: AppAuthNavigator(),
  );

  static const destinationResolver = AuthDestinationResolver(
    requiresVerifiedEmail: true,
  );
}
