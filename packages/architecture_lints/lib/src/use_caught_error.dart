import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';

class UseCaughtError extends ArchitectureRule {
  UseCaughtError()
    : super(
        name: 'use_caught_error',
        description: 'Errors are never swallowed.',
        problem: 'The error caught here is never used.',
        correction: 'Return it in a failure, or rethrow it.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry.addCatchClause(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final UseCaughtError rule;
  final RuleContext context;

  @override
  void visitCatchClause(CatchClause node) {
    final search = _ErrorUse(node.exceptionParameter?.name.lexeme);
    node.body.accept(search);
    if (context.isInLibDir && !search.isUsed) {
      rule.reportAtToken(node.catchKeyword ?? node.onKeyword!);
    }
  }
}

class _ErrorUse extends RecursiveAstVisitor<void> {
  _ErrorUse(this.errorName);

  final String? errorName;
  bool isUsed = false;

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) =>
      isUsed = isUsed || node.name == errorName;

  @override
  void visitRethrowExpression(RethrowExpression node) => isUsed = true;
}
