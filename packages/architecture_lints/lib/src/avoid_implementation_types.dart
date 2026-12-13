import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';

class AvoidImplementationTypes extends ArchitectureRule {
  AvoidImplementationTypes()
    : super(
        name: 'avoid_implementation_types',
        description:
            'What a class receives is typed by its interface, never by an '
            'Impl.',
        problem: "'{0}' is an implementation.",
        correction: 'Use the interface it implements.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry.addFieldDeclaration(this, visitor);
    registry.addRegularFormalParameter(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AvoidImplementationTypes rule;
  final RuleContext context;

  @override
  void visitFieldDeclaration(FieldDeclaration node) => _check(node.fields.type);

  @override
  void visitRegularFormalParameter(RegularFormalParameter node) =>
      _check(node.type);

  void _check(TypeAnnotation? type) {
    if (context.isInLibDir &&
        type is NamedType &&
        type.name.lexeme.endsWith('Impl')) {
      rule.reportAtNode(type, arguments: [type.name.lexeme]);
    }
  }
}
