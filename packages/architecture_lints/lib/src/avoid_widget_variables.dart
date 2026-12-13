import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'class_role.dart';

class AvoidWidgetVariables extends ArchitectureRule {
  AvoidWidgetVariables()
    : super(
        name: 'avoid_widget_variables',
        description:
            'Pages and components keep no variables of their own: the '
            'store holds them.',
        problem: "'{0}' can change inside '{1}'.",
        correction: "Move it to the feature's store.",
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry.addClassDeclaration(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AvoidWidgetVariables rule;
  final RuleContext context;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final isState = node.extendsClause?.superclass.name.lexeme == 'State';
    if (!context.isInLibDir || !isState) {
      return;
    }
    final changing = node.fieldDeclarations.where(
      (f) => !f.isStatic && !f.fields.isFinal,
    );
    for (final field in changing.expand((f) => f.fields.variables)) {
      rule.reportAtToken(
        field.name,
        arguments: [field.name.lexeme, node.namePart.typeName.lexeme],
      );
    }
  }
}
