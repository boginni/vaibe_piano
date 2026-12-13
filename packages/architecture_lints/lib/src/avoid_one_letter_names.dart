import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/element/type.dart';

import 'architecture_rule.dart';
import 'named_variable_visitor.dart';

class AvoidOneLetterNames extends ArchitectureRule {
  AvoidOneLetterNames()
    : super(
        name: 'avoid_one_letter_names',
        description: 'A name has more than one letter, except i and in one-line closures.',
        problem: "'{0}' is one letter, so it says nothing.",
        correction: 'Name it after what it holds.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);

    registry.addVariableDeclaration(this, visitor);
    registry.addDeclaredIdentifier(this, visitor);
    registry.addDeclaredVariablePattern(this, visitor);
    registry.addRegularFormalParameter(this, visitor);
  }
}

class _Visitor extends NamedVariableVisitor {
  _Visitor(this.rule, this.context);

  final AvoidOneLetterNames rule;
  final RuleContext context;

  @override
  void checkVariable(Token name, DartType? type) {
    final isOneLetter = RegExp(r'^[a-zA-Z]$').hasMatch(name.lexeme);

    if (context.isInLibDir && isOneLetter && name.lexeme != 'i') {
      rule.reportAtToken(name, arguments: [name.lexeme]);
    }
  }

  @override
  void checkParameter(
    Token name,
    DartType? type, {
    required bool isNamed,
    required bool isOfOneLineClosure,
  }) {
    if (!isOfOneLineClosure) {
      checkVariable(name, type);
    }
  }
}
