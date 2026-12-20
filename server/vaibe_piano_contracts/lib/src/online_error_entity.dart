import 'online_error_reason_enum.dart';

class OnlineErrorEntity {
  const OnlineErrorEntity(this.reason);

  factory OnlineErrorEntity.fromJson(Map<String, dynamic> json) =>
      OnlineErrorEntity(
        OnlineErrorReasonEnum.values.byName(json['reason'] as String),
      );

  final OnlineErrorReasonEnum reason;

  Map<String, dynamic> toJson() => {'reason': reason.name};
}
