import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import 'class_role.dart';

class AvoidMutableFields extends MultiAnalysisRule {
  AvoidMutableFields()
    : super(
        name: 'avoid_mutable_fields',
        description:
            'Controllers, datasources and repositories only hold what they '
            'receive. What changes lives in a store passed to them.',
      );

  static const reassignable = LintCode(
    'avoid_mutable_fields',
    "'{0}' can be reassigned inside '{1}'.",
    correctionMessage:
        'Move it to a store and receive that store. Outside the UI, a store is '
        'a plain class that does not extend ChangeNotifier.',
    uniqueName: 'avoid_mutable_fields_reassignable',
  );

  static const createdInside = LintCode(
    'avoid_mutable_fields',
    "'{1}' creates '{0}' instead of receiving it.",
    correctionMessage:
        'Receive it through the constructor. If it holds state, move it to a '
        'store.',
    uniqueName: 'avoid_mutable_fields_created_inside',
  );

  @override
  List<LintCode> get diagnosticCodes => const [reassignable, createdInside];

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addClassDeclaration(this, _MutableFieldsVisitor(this, context));
  }
}

class _MutableFieldsVisitor extends SimpleAstVisitor<void> {
  _MutableFieldsVisitor(this.rule, this.context);

  final AvoidMutableFields rule;
  final RuleContext context;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final mustHaveNoMutableFields =
        node.isController || node.isDatasource || node.isRepository;
    if (context.isInLibDir && mustHaveNoMutableFields) {
      _reportMutableFields(node);
    }
  }

  void _reportMutableFields(ClassDeclaration node) {
    final className = node.namePart.typeName.lexeme;
    final instanceFields = node.fieldDeclarations.where((f) => !f.isStatic);
    for (final declaration in instanceFields) {
      final isAssignedOnlyByConstructor =
          declaration.fields.isFinal && declaration.fields.lateKeyword == null;
      for (final field in declaration.fields.variables) {
        if (!isAssignedOnlyByConstructor) {
          _report(field, className, reason: AvoidMutableFields.reassignable);
        } else if (field.initializer != null) {
          _report(field, className, reason: AvoidMutableFields.createdInside);
        }
      }
    }
  }

  void _report(
    VariableDeclaration field,
    String className, {
    required LintCode reason,
  }) {
    rule.reportAtToken(
      field.name,
      diagnosticCode: reason,
      arguments: [field.name.lexeme, className],
    );
  }
}
