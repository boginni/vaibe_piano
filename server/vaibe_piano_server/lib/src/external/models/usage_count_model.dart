class UsageCountModel {
  const UsageCountModel({
    required this.inputTokens,
    required this.outputTokens,
    required this.reservedTokens,
    this.version,
  });

  static const none = UsageCountModel(
    inputTokens: 0,
    outputTokens: 0,
    reservedTokens: 0,
  );

  final int inputTokens;
  final int outputTokens;
  final int reservedTokens;

  /// QUIRK: Firestore's updateTime, the precondition of the next write.
  final String? version;

  int get spentOrHeldTokens => inputTokens + outputTokens + reservedTokens;

  UsageCountModel reserving(int tokens) => UsageCountModel(
    inputTokens: inputTokens,
    outputTokens: outputTokens,
    reservedTokens: reservedTokens + tokens,
    version: version,
  );
}
