import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/instrument_entity.dart';

class InstrumentLoadFailure extends Failure {
  const InstrumentLoadFailure(this.instrument, this.error, super.stackTrace);

  final InstrumentEntity instrument;
  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'InstrumentLoadFailure: ${instrument.name}: $error';
}
