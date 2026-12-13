import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'source_location.dart';

class RespectLayers extends ArchitectureRule {
  RespectLayers()
    : super(
        name: 'respect_layers',
        description:
            'The ui never imports external, external never imports the '
            'ui, and the domain imports neither of them nor Flutter.',
        problem: "The {0} layer imports '{1}'.",
        correction:
            'Depend on a contract of the domain. Only '
            'app_dependencies.dart may import every layer.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry.addImportDirective(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final RespectLayers rule;
  final RuleContext context;

  @override
  void visitImportDirective(ImportDirective node) {
    const forbiddenByLayer = {
      'domain': ['external', 'ui'],
      'external': ['ui'],
      'ui': ['external'],
    };
    final uri = node.libraryImport?.importedLibrary?.uri;
    if (uri == null || context.fileName == 'app_dependencies.dart') {
      return;
    }
    for (final MapEntry(key: layer, value: forbidden)
        in forbiddenByLayer.entries) {
      if (!context.isInLayer(layer)) {
        continue;
      }
      final isForbiddenLayer =
          context.isOwnLibrary(uri) &&
          forbidden.any((other) => uri.path.contains('/src/$other/'));
      final isFlutterInDomain =
          layer == 'domain' &&
          uri.isScheme('package') &&
          uri.pathSegments.first == 'flutter';
      if (isForbiddenLayer || isFlutterInDomain) {
        rule.reportAtNode(
          node.uri,
          arguments: [layer, node.uri.stringValue ?? ''],
        );
      }
    }
  }
}
