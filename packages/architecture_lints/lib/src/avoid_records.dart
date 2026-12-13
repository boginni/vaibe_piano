import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';

class AvoidRecords extends ArchitectureRule {
  AvoidRecords()
    : super(
        name: 'avoid_records',
        description:
            'Values that go together are a class with a name. Only a switch '
            'may look at several at once.',
        problem: 'This is a record.',
        correction: 'Make it a class whose name and fields say what it holds.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry.addRecordTypeAnnotation(this, visitor);
    registry.addRecordLiteral(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AvoidRecords rule;
  final RuleContext context;

  @override
  void visitRecordTypeAnnotation(RecordTypeAnnotation node) => _report(node);

  @override
  void visitRecordLiteral(RecordLiteral node) {
    final parent = node.parent;
    final isSwitchedOn =
        (parent is SwitchStatement && parent.expression == node) ||
        (parent is SwitchExpression && parent.expression == node);
    if (!isSwitchedOn) {
      _report(node);
    }
  }

  void _report(AstNode node) {
    if (context.isInLibDir) {
      rule.reportAtNode(node);
    }
  }
}
