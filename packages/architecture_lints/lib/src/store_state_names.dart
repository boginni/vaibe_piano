import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';

class StoreStateNames extends ArchitectureRule {
  StoreStateNames()
    : super(
        name: 'store_state_names',
        description:
            'A StoreState is initial, loading, empty, success or failure.',
        problem: "'{0}' is not one of the states a '{1}' can have.",
        correction:
            'The only states are Initial, Loading, Empty, Success and '
            'Failure. What differs inside one of them is data in that '
            'state.',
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

  final StoreStateNames rule;
  final RuleContext context;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final parent = node.extendsClause?.superclass.name.lexeme;
    if (!context.isInLibDir ||
        parent == null ||
        !parent.endsWith('StoreState')) {
      return;
    }
    final store = parent.substring(0, parent.length - 'State'.length);
    final allowedNames = {
      for (final state in const [
        'Initial',
        'Loading',
        'Empty',
        'Success',
        'Failure',
      ])
        '$store${state}State',
    };
    final name = node.namePart.typeName;
    if (!allowedNames.contains(name.lexeme)) {
      rule.reportAtToken(name, arguments: [name.lexeme, parent]);
    }
  }
}
