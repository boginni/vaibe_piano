abstract interface class AccountRepository {
  Future<String> accountIdOf(String idToken);
}
