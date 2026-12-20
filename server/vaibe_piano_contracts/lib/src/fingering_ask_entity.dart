class FingeringAskEntity {
  const FingeringAskEntity(this.request);

  factory FingeringAskEntity.fromJson(Map<String, dynamic> json) =>
      FingeringAskEntity(json['request'] as String);

  final String request;

  Map<String, dynamic> toJson() => {'request': request};
}
