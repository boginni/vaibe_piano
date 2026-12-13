class AccountEntity {
  const AccountEntity({
    required this.id,
    this.email = '',
    this.displayName = '',
    this.isGuest = false,
    this.isEmailVerified = false,
  });

  final String id;
  final String email;
  final String displayName;

  /// Using the app without an account: nothing to sign in with yet.
  final bool isGuest;

  final bool isEmailVerified;

  @override
  bool operator ==(Object other) =>
      other is AccountEntity &&
      other.id == id &&
      other.email == email &&
      other.displayName == displayName &&
      other.isGuest == isGuest &&
      other.isEmailVerified == isEmailVerified;

  @override
  int get hashCode =>
      Object.hash(id, email, displayName, isGuest, isEmailVerified);
}
