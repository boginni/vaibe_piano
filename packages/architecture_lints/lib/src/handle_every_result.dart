import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'result_type.dart';

class HandleEveryResult extends ArchitectureRule {
  HandleEveryResult()
    : super(
        name: 'handle_every_result',
        description: 'A Result is never thrown away.',
        problem: 'This Result is thrown away, so its failure is never seen.',
        correction: 'Keep it in a variable and handle its failure.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry.addExpressionStatement(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final HandleEveryResult rule;
  final RuleContext context;

  @override
  void visitExpressionStatement(ExpressionStatement node) {
    if (!context.isInLibDir) {
      return;
    }
    final expression = node.expression;
    final thrownAway = switch (expression) {
      MethodInvocation(methodName: SimpleIdentifier(name: 'unawaited')) =>
        expression.argumentList.arguments.first.argumentExpression,
      AssignmentExpression() => null,
      _ => expression,
    };
    final type = thrownAway?.staticType;
    if (type.isResult || type.isFutureOfResult) {
      rule.reportAtNode(expression);
    }
  }
}
