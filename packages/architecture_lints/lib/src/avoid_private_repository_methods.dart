import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import 'class_role.dart';

class AvoidPrivateRepositoryMethods extends AnalysisRule {
  AvoidPrivateRepositoryMethods()
    : super(
        name: 'avoid_private_repository_methods',
        description: 'Repositories have no private methods.',
      );

  static const _code = LintCode(
    'avoid_private_repository_methods',
    "'{0}' is a private method inside '{1}'.",
    correctionMessage:
        'Write it inside the method that calls it, or move it to the '
        'datasource, model or entity it belongs to.',
  );

  @override
  LintCode get diagnosticCode => _code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addClassDeclaration(this, _PrivateMethodsVisitor(this, context));
  }
}

class _PrivateMethodsVisitor extends SimpleAstVisitor<void> {
  _PrivateMethodsVisitor(this.rule, this.context);

  final AnalysisRule rule;
  final RuleContext context;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    if (context.isInLibDir && node.isRepository) {
      _reportPrivateMethods(node);
    }
  }

  void _reportPrivateMethods(ClassDeclaration node) {
    final className = node.namePart.typeName.lexeme;
    final privateMethods = node.methodDeclarations.where(
      (method) => method.name.lexeme.startsWith('_'),
    );
    for (final method in privateMethods) {
      rule.reportAtToken(
        method.name,
        arguments: [method.name.lexeme, className],
      );
    }
  }
}
