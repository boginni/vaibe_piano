import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/element/type.dart';

import 'architecture_rule.dart';
import 'result_type.dart';

class ResultVariableSuffix extends ArchitectureRule {
  ResultVariableSuffix()
    : super(
        name: 'result_variable_suffix',
        description:
            "A variable holding a Result is named 'result', or ends with "
            'Result.',
        problem: "'{0}' holds a Result, but its name does not say so.",
        correction: "Name it 'result', or end it with Result: 'soundResult'.",
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry.addVariableDeclaration(this, visitor);
    registry.addDeclaredVariablePattern(this, visitor);
    registry.addDeclaredIdentifier(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final ResultVariableSuffix rule;
  final RuleContext context;

  @override
  void visitVariableDeclaration(VariableDeclaration node) =>
      _check(node.name, node.declaredFragment?.element.type);

  @override
  void visitDeclaredVariablePattern(DeclaredVariablePattern node) =>
      _check(node.name, node.declaredFragment?.element.type);

  @override
  void visitDeclaredIdentifier(DeclaredIdentifier node) =>
      _check(node.name, node.declaredFragment?.element.type);

  void _check(Token name, DartType? type) {
    final hasSuffix = name.lexeme == 'result' || name.lexeme.endsWith('Result');
    if (context.isInLibDir && type.isResult && !hasSuffix) {
      rule.reportAtToken(name, arguments: [name.lexeme]);
    }
  }
}
