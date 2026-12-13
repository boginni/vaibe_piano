import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'code_lines.dart';

class SpaceOutMethods extends ArchitectureRule {
  SpaceOutMethods()
    : super(
        name: 'space_out_methods',
        description:
            'A method of more than 6 lines has 3 blank lines for every 10 '
            'lines of code, or one between all its statements.',
        problem: '{0} lines of code with {1} blank lines. It needs {2}.',
        correction: 'Separate its steps with blank lines.',
      );

  static const longestWithoutBlankLines = 6;
  static const blankShare = 0.3;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry.addBlockFunctionBody(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final SpaceOutMethods rule;
  final RuleContext context;

  @override
  void visitBlockFunctionBody(BlockFunctionBody node) {
    final owner = node.parent;
    final isMethod =
        owner is MethodDeclaration ||
        owner is ConstructorDeclaration ||
        (owner is FunctionExpression &&
            owner.parent?.parent is CompilationUnit);
    if (!context.isInLibDir || !isMethod || node.block.statements.isEmpty) {
      return;
    }

    final lines = CodeLines.between(
      node.block.statements.first.beginToken,
      node.block.statements.last.endToken,
      context.currentUnit!.unit.lineInfo,
    );
    if (lines.code <= SpaceOutMethods.longestWithoutBlankLines) {
      return;
    }

    final gaps = _StatementGaps();
    node.accept(gaps);

    final wanted = (lines.code * SpaceOutMethods.blankShare).floor();
    final needed = wanted < gaps.count ? wanted : gaps.count;

    if (lines.blank < needed) {
      rule.reportAtToken(
        switch (owner) {
          MethodDeclaration() => owner.name,
          ConstructorDeclaration() =>
            owner.name ?? owner.firstTokenAfterCommentAndMetadata,
          _ => node.block.leftBracket,
        },
        arguments: [lines.code, lines.blank, needed],
      );
    }
  }
}

// The places where a blank line can go.
class _StatementGaps extends RecursiveAstVisitor<void> {
  int count = 0;

  @override
  void visitBlock(Block node) {
    if (node.statements.isNotEmpty) {
      count += node.statements.length - 1;
    }

    super.visitBlock(node);
  }
}
