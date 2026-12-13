import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'class_role.dart';

class StoreStartsInitial extends ArchitectureRule {
  StoreStartsInitial()
    : super(
        name: 'store_starts_initial',
        description: 'A store begins in the initial state.',
        problem: "'{0}' does not begin with '{1}.initial()'.",
        correction:
            'Begin with the initial state. Only the controller moves the '
            'store on.',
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

  final StoreStartsInitial rule;
  final RuleContext context;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final isStore = node.namePart.typeName.lexeme.endsWith('Store');
    if (!context.isInLibDir || !isStore) {
      return;
    }
    final instanceFields = node.fieldDeclarations.where((f) => !f.isStatic);
    for (final declaration in instanceFields) {
      for (final field in declaration.fields.variables) {
        final stateName = field.declaredFragment?.element.type.element?.name;
        if (stateName != null &&
            stateName.endsWith('StoreState') &&
            !_isInitialState(field.initializer)) {
          rule.reportAtToken(
            field.name,
            arguments: [field.name.lexeme, stateName],
          );
        }
      }
    }
  }

  bool _isInitialState(Expression? value) => switch (value) {
    InstanceCreationExpression() =>
      value.constructorName.name?.name == 'initial',
    DotShorthandConstructorInvocation() =>
      value.constructorName.name == 'initial',
    _ => false,
  };
}
