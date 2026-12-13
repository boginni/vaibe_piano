import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import 'class_role.dart';

class AvoidStaticValues extends AnalysisRule {
  AvoidStaticValues()
    : super(
        name: 'avoid_static_values',
        description:
            'Controllers, datasources and repositories hold no static values.',
      );

  static const _code = LintCode(
    'avoid_static_values',
    "'{0}' is a static value inside '{1}'.",
    correctionMessage:
        'Receive it through the constructor, or move it to the entity or '
        'settings class it describes.',
  );

  @override
  LintCode get diagnosticCode => _code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addClassDeclaration(this, _StaticValuesVisitor(this, context));
  }
}

class _StaticValuesVisitor extends SimpleAstVisitor<void> {
  _StaticValuesVisitor(this.rule, this.context);

  final AnalysisRule rule;
  final RuleContext context;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final mustHaveNoStaticValues =
        node.isController || node.isDatasource || node.isRepository;
    if (context.isInLibDir && mustHaveNoStaticValues) {
      _reportStaticFields(node);
    }
  }

  void _reportStaticFields(ClassDeclaration node) {
    final className = node.namePart.typeName.lexeme;
    final staticFields = node.fieldDeclarations.where((f) => f.isStatic);
    for (final declaration in staticFields) {
      for (final field in declaration.fields.variables) {
        rule.reportAtToken(
          field.name,
          arguments: [field.name.lexeme, className],
        );
      }
    }
  }
}
