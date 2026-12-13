import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';

class AvoidComments extends ArchitectureRule {
  AvoidComments()
    : super(
        name: 'avoid_comments',
        description:
            'Code that needs a comment is not readable. Only documentation '
            '(///) and TODO are allowed.',
        problem: 'The code here needs a comment to be understood.',
        correction:
            'Do not just delete it: say it in code. '
            'A limit (0 to 127): an assert in the constructor. '
            'A unit (in seconds): the name (gateSeconds) or the type '
            '(Duration). '
            'Something worked out from other fields: a getter. '
            'What it is: a better name. '
            'When null has a meaning: a method or a class for that case. '
            'Why it is odd, which no name can say: ///. '
            'What is left to do: TODO.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry.addCompilationUnit(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AvoidComments rule;
  final RuleContext context;

  static final _allowed = RegExp(
    r'^(///|/\*\*|//\s*(TODO|ignore(_for_file)?:))',
  );

  @override
  void visitCompilationUnit(CompilationUnit node) {
    if (!context.isInLibDir) {
      return;
    }

    int lineOf(int offset) => node.lineInfo.getLocation(offset).lineNumber;
    Token? token = node.beginToken;

    while (token != null) {
      final previous = token.previous;
      final codeLine = previous == null || previous.isEof
          ? 0
          : lineOf(previous.end);
      _checkCommentsBefore(token, lineOf: lineOf, codeLine: codeLine);
      token = token.isEof ? null : token.next;
    }
  }

  // Lines of comment one after another are one comment, allowed or not as a
  // whole. One at the end of a line of code stands alone.
  void _checkCommentsBefore(
    Token token, {
    required int Function(int offset) lineOf,
    required int codeLine,
  }) {
    var lineItGoesOnAt = -1;
    Token? comment = token.precedingComments;

    while (comment != null) {
      final line = lineOf(comment.offset);
      final isAfterCode = line == codeLine;

      if (line != lineItGoesOnAt && !_allowed.hasMatch(comment.lexeme)) {
        rule.reportAtToken(comment);
      }

      lineItGoesOnAt = isAfterCode ? -1 : lineOf(comment.end) + 1;
      comment = comment.next;
    }
  }
}
