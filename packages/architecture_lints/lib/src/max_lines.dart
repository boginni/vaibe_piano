import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'code_lines.dart';
import 'source_location.dart';

class MaxLines extends ArchitectureRule {
  MaxLines()
    : super(
        name: 'max_lines',
        description:
            'A class has at most 200 lines, a method 50 and a build method '
            '100. Blank lines and comments are not counted.',
        problem: "'{0}' has {1} lines of code. The most is {2}.",
        correction:
            'Give part of what it does to a class of its own. Do not cut it '
            'into private methods only to make it shorter.',
      );

  static const maxInClass = 200;
  static const maxInMethod = 50;
  static const maxInBuild = 100;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry.addClassDeclaration(this, visitor);
    registry.addMethodDeclaration(this, visitor);
    registry.addConstructorDeclaration(this, visitor);
    registry.addFunctionDeclaration(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final MaxLines rule;
  final RuleContext context;

  @override
  void visitClassDeclaration(ClassDeclaration node) =>
      _check(node, node.namePart.typeName, most: MaxLines.maxInClass);

  @override
  void visitMethodDeclaration(MethodDeclaration node) => _check(
    node,
    node.name,
    most: node.name.lexeme == 'build'
        ? MaxLines.maxInBuild
        : MaxLines.maxInMethod,
  );

  @override
  void visitConstructorDeclaration(ConstructorDeclaration node) => _check(
    node,
    node.name ?? node.firstTokenAfterCommentAndMetadata,
    most: MaxLines.maxInMethod,
  );

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    if (node.parent is CompilationUnit) {
      _check(node, node.name, most: MaxLines.maxInMethod);
    }
  }

  void _check(AnnotatedNode node, Token name, {required int most}) {
    final canBeLong =
        context.isEntityOrModel || context.fileName == 'app_dependencies.dart';
    if (!context.isInLibDir || canBeLong) {
      return;
    }
    final lines = CodeLines.of(node, context.currentUnit!.unit.lineInfo).code;
    if (lines > most) {
      rule.reportAtToken(name, arguments: [name.lexeme, lines, most]);
    }
  }
}
