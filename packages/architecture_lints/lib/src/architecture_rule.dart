import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/error/error.dart';

abstract class ArchitectureRule extends AnalysisRule {
  ArchitectureRule({
    required super.name,
    required super.description,
    required String problem,
    required String correction,
  }) : diagnosticCode = LintCode(name, problem, correctionMessage: correction);

  @override
  final LintCode diagnosticCode;
}
