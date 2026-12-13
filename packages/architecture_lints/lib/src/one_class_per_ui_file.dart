import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'source_location.dart';

class OneClassPerUiFile extends ArchitectureRule {
  OneClassPerUiFile()
    : super(
        name: 'one_class_per_ui_file',
        description:
            'A component file holds one class; a page file, the page and '
            'its State.',
        problem: "'{0}' is another class in this file.",
        correction: 'Move it to a component in its own file.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry.addCompilationUnit(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final OneClassPerUiFile rule;
  final RuleContext context;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    if (!context.isInFolder('components') && !context.isInFolder('pages')) {
      return;
    }
    final classes = node.declarations.whereType<ClassDeclaration>().where(
      (c) => c.extendsClause?.superclass.name.lexeme != 'State',
    );
    for (final extra in classes.skip(1)) {
      final name = extra.namePart.typeName;
      rule.reportAtToken(name, arguments: [name.lexeme]);
    }
  }
}
