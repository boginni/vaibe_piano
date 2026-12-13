import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'source_location.dart';

class EnumNames extends ArchitectureRule {
  EnumNames()
    : super(
        name: 'enum_names',
        description:
            'An enum ends with Enum and lives in a file named after it.',
        problem: "'{0}' should be in a file of its own, '{1}'.",
        correction: 'End its name with Enum, and name the file after it.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry.addEnumDeclaration(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final EnumNames rule;
  final RuleContext context;

  @override
  void visitEnumDeclaration(EnumDeclaration node) {
    final name = node.namePart.typeName;
    final withSuffix = name.lexeme.endsWith('Enum')
        ? name.lexeme
        : '${name.lexeme}Enum';
    final words = withSuffix.replaceAllMapped(
      RegExp('(?<=[a-z0-9])[A-Z]'),
      (capital) => '_${capital[0]}',
    );
    final expectedFile = '${words.toLowerCase()}.dart';
    if (context.isInLibDir &&
        (withSuffix != name.lexeme || context.fileName != expectedFile)) {
      rule.reportAtToken(name, arguments: [name.lexeme, expectedFile]);
    }
  }
}
