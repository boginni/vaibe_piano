import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/dart/ast/token.dart';

import 'architecture_rule.dart';

class AvoidWidgetMethods extends ArchitectureRule {
  AvoidWidgetMethods()
    : super(
        name: 'avoid_widget_methods',
        description: 'Only build returns widgets.',
        problem: "'{0}' returns widgets.",
        correction: 'Make it a component or a widget in its own file.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry.addMethodDeclaration(this, visitor);
    registry.addFunctionDeclaration(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AvoidWidgetMethods rule;
  final RuleContext context;

  // One a framework asks for, as a route's toScreen, can't be avoided.
  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    final isOverride = node.metadata.any((a) => a.name.name == 'override');
    if (!isOverride) {
      _check(node.name, node.returnType?.type);
    }
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) =>
      _check(node.name, node.returnType?.type);

  void _check(Token name, DartType? returnType) {
    if (context.isInLibDir && _holdsWidgets(returnType)) {
      rule.reportAtToken(name, arguments: [name.lexeme]);
    }
  }

  bool _holdsWidgets(DartType? type) {
    if (type is! InterfaceType) {
      return false;
    }

    final isWidget = [type, ...type.allSupertypes].any(
      (t) =>
          t.element.name == 'Widget' &&
          t.element.library.uri.path.startsWith('flutter/'),
    );

    return isWidget || type.typeArguments.any(_holdsWidgets);
  }
}
