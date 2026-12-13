import 'package:feature_auth/feature_auth.dart';

import '../../../domain/dto/entities/account/account_entity.dart';

class AccountModel extends AccountEntity {
  const AccountModel({
    required super.id,
    super.email,
    super.displayName,
    super.isGuest,
    super.isEmailVerified,
  });

  factory AccountModel.fromUser(AuthUserEntity user) => AccountModel(
    id: user.id,
    email: user.email,
    displayName: user.displayName,
    isGuest: user.isGuest,
    isEmailVerified: user.isEmailVerified,
  );
}
