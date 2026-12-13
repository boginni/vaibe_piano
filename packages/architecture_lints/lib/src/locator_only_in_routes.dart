import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'source_location.dart';

class LocatorOnlyInRoutes extends ArchitectureRule {
  LocatorOnlyInRoutes()
    : super(
        name: 'locator_only_in_routes',
        description: 'Only routes use the service locator.',
        problem: 'AppDependencies is used outside a route.',
        correction:
            'Receive it through the constructor. Only a *_route.dart file '
            'and main.dart ask AppDependencies.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry.addMethodInvocation(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final LocatorOnlyInRoutes rule;
  final RuleContext context;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final target = node.target;
    final isRoute =
        context.fileName.endsWith('_route.dart') ||
        context.fileName == 'main.dart';
    if (context.isInLibDir &&
        !isRoute &&
        target is Identifier &&
        target.name == 'AppDependencies') {
      rule.reportAtNode(node);
    }
  }
}
