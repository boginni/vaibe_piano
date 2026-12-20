import 'package:vaibe_piano_contracts/vaibe_piano_contracts.dart';

import '../../domain/failures/online_failure.dart';
import '../../domain/repositories/account_repository.dart';
import '../datasources/firebase_account_datasource.dart';

class AccountRepositoryImpl implements AccountRepository {
  const AccountRepositoryImpl(this.datasource);

  final FirebaseAccountDatasource datasource;

  @override
  Future<String> accountIdOf(String idToken) async {
    final user = await datasource.lookUp(idToken);
    final providers = user['providerUserInfo'] as List? ?? const [];
    final isGuest = providers.isEmpty && user['email'] == null;

    if (isGuest) {
      throw const OnlineFailure(OnlineErrorReasonEnum.accountRequired);
    }

    return user['localId'] as String;
  }
}
