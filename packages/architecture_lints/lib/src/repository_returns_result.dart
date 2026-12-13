import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'class_role.dart';
import 'result_type.dart';

class RepositoryReturnsResult extends ArchitectureRule {
  RepositoryReturnsResult()
    : super(
        name: 'repository_returns_result',
        description:
            'What a repository does asynchronously returns a Future of a '
            'Result.',
        problem: "'{0}' in '{1}' is asynchronous and does not return a Result.",
        correction:
            'Return Future<Result<T>>, so that whoever calls it handles '
            'the failure.',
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

  final RepositoryReturnsResult rule;
  final RuleContext context;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final className = node.namePart.typeName.lexeme;
    if (!context.isInLibDir || !className.endsWith('Repository')) {
      return;
    }
    for (final method in node.methodDeclarations) {
      final type = method.returnType?.type;
      if (type.isFuture && !type.isFutureOfResult) {
        rule.reportAtToken(
          method.name,
          arguments: [method.name.lexeme, className],
        );
      }
    }
  }
}
