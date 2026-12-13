import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';

class AvoidHardcodedText extends ArchitectureRule {
  AvoidHardcodedText()
    : super(
        name: 'avoid_hardcoded_text',
        description: 'Text shown to the player comes from the .arb files.',
        problem: 'This text is written in the code.',
        correction: 'Add it to both .arb files and use context.l10n.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry.addInstanceCreationExpression(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AvoidHardcodedText rule;
  final RuleContext context;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final text = node.argumentList.arguments.firstOrNull?.argumentExpression;
    final isText = node.constructorName.type.name.lexeme == 'Text';
    if (context.isInLibDir &&
        isText &&
        text is StringLiteral &&
        _hasWords(text)) {
      rule.reportAtNode(text);
    }
  }

  bool _hasWords(StringLiteral text) => switch (text) {
    SimpleStringLiteral() => text.value.contains(_letter),
    AdjacentStrings() => text.strings.any(_hasWords),
    StringInterpolation() => text.elements.whereType<InterpolationString>().any(
      (part) => part.value.contains(_letter),
    ),
  };

  static final _letter = RegExp(r'\p{L}', unicode: true);
}
