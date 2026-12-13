import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'source_location.dart';

class AvoidConstructorLogic extends ArchitectureRule {
  AvoidConstructorLogic()
    : super(
        name: 'avoid_constructor_logic',
        description: 'Constructors run no logic.',
        problem: "The constructor of '{0}' has a body.",
        correction:
            'Only assign fields. Move the rest to a method called '
            'explicitly, such as init(), or to a getter.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry.addConstructorDeclaration(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AvoidConstructorLogic rule;
  final RuleContext context;

  @override
  void visitConstructorDeclaration(ConstructorDeclaration node) {
    final isParsing = node.factoryKeyword != null && context.isEntityOrModel;
    if (context.isInLibDir && !isParsing && node.body is BlockFunctionBody) {
      final className = node.declaredFragment?.element.enclosingElement.name;
      rule.reportAtNode(node.parameters, arguments: [className ?? '']);
    }
  }
}
