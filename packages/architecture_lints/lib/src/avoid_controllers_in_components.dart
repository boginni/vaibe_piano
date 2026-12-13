import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'class_role.dart';
import 'source_location.dart';

class AvoidControllersInComponents extends ArchitectureRule {
  AvoidControllersInComponents()
    : super(
        name: 'avoid_controllers_in_components',
        description:
            'Components and widgets take data, stores and callbacks, '
            "never one of the app's controllers.",
        problem:
            "'{1}' receives '{0}', one of the app's controllers or "
            'repositories.',
        correction:
            'Receive the data, the store or a callback. The page wires '
            'controllers to components.',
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

  final AvoidControllersInComponents rule;
  final RuleContext context;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final className = node.namePart.typeName.lexeme;
    final isComponent =
        className.endsWith('Component') || className.endsWith('Widget');
    if (!context.isInLibDir || !isComponent) {
      return;
    }
    for (final declaration in node.fieldDeclarations) {
      for (final field in declaration.fields.variables) {
        final type = field.declaredFragment?.element.type.element;
        final typeName = type?.name ?? '';
        final isLogic =
            typeName.endsWith('Controller') || typeName.endsWith('Repository');
        if (isLogic && context.isOwnLibrary(type?.library?.uri)) {
          rule.reportAtToken(
            field.name,
            arguments: [field.name.lexeme, className],
          );
        }
      }
    }
  }
}
