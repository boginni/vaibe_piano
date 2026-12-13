import 'package:feature_auth/feature_auth.dart';

import '../../../domain/dto/entities/account/account_entity.dart';

abstract final class AccountModel {
  static AccountEntity fromUser(AuthUserEntity user) => AccountEntity(
    id: user.id,
    email: user.email,
    displayName: user.displayName,
    isGuest: user.isGuest,
    isEmailVerified: user.isEmailVerified,
  );
}
