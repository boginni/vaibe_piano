import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'class_role.dart';

class ConstControllers extends ArchitectureRule {
  ConstControllers()
    : super(
        name: 'const_controllers',
        description: 'Controllers are const, stateless classes.',
        problem: "The constructor of '{0}' is not const.",
        correction:
            'A controller only holds what it receives, so its constructor '
            'can be const.',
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

  final ConstControllers rule;
  final RuleContext context;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    if (!context.isInLibDir || !node.isController) {
      return;
    }
    final name = node.namePart.typeName;
    final constructors = node.body.members
        .whereType<ConstructorDeclaration>()
        .where((c) => c.factoryKeyword == null);
    final isConst =
        constructors.isNotEmpty &&
        constructors.every((c) => c.constKeyword != null);
    if (!isConst) {
      rule.reportAtToken(name, arguments: [name.lexeme]);
    }
  }
}
