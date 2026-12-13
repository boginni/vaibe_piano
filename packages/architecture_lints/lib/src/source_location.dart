import 'package:analyzer/analysis_rule/rule_context.dart';

extension SourceLocation on RuleContext {
  String get path => currentUnit!.file.path.replaceAll(r'\', '/');

  String get fileName => path.split('/').last;

  bool isInFolder(String folder) => isInLibDir && path.contains('/$folder/');

  bool isInLayer(String layer) => isInFolder('lib/src/$layer');

  bool get isEntityOrModel =>
      isInFolder('dto/entities') || isInFolder('dto/models');

  bool isOwnLibrary(Uri? uri) =>
      uri != null &&
      uri.isScheme('package') &&
      uri.pathSegments.first == libraryElement?.uri.pathSegments.firstOrNull;
}
