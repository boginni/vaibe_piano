import 'package:vaibe_piano_contracts/vaibe_piano_contracts.dart';

class OnlineFailure implements Exception {
  const OnlineFailure(this.reason, [this.detail = '']);

  final OnlineErrorReasonEnum reason;
  final String detail;

  @override
  String toString() => 'OnlineFailure(${reason.name}) $detail';
}
