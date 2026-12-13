import 'package:analyzer/dart/element/type.dart';

extension ResultType on DartType? {
  bool get isResult => _isNamed('Result', 'error_handler_with_result');

  bool get isFuture => _isNamed('Future', 'async');

  bool get isFutureOfResult =>
      isFuture && (this! as InterfaceType).typeArguments.first.isResult;

  bool _isNamed(String name, String library) {
    final type = this;
    return type is InterfaceType &&
        type.element.name == name &&
        type.element.library.uri.pathSegments.first == library;
  }
}
