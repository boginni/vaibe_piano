import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';

/// Visits every variable whose name was chosen where it is written: not a
/// field, nor what an override or a `:final name` pattern takes from elsewhere.
abstract class NamedVariableVisitor extends SimpleAstVisitor<void> {
  void checkVariable(Token name, DartType? type);

  void checkParameter(
    Token name,
    DartType? type, {
    required bool isNamed,
    required bool isOfOneLineClosure,
  });

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    final owner = node.parent?.parent;

    if (owner is! FieldDeclaration) {
      checkVariable(node.name, node.declaredFragment?.element.type);
    }
  }

  @override
  void visitDeclaredIdentifier(DeclaredIdentifier node) =>
      checkVariable(node.name, node.declaredFragment?.element.type);

  @override
  void visitDeclaredVariablePattern(DeclaredVariablePattern node) {
    final field = node.thisOrAncestorOfType<PatternField>();
    final isNamedByField = field?.name != null && field?.name?.name == null;

    if (!isNamedByField) {
      checkVariable(node.name, node.declaredFragment?.element.type);
    }
  }

  @override
  void visitRegularFormalParameter(RegularFormalParameter node) {
    final name = node.name;
    final owner = node.parent?.parent;

    if (name == null || owner == null || _isGivenByOverride(owner)) {
      return;
    }

    final isOfFunctionType = owner is GenericFunctionType;
    final isOfOneLineClosure =
        owner is FunctionExpression &&
        owner.parent is! FunctionDeclaration &&
        owner.body is ExpressionFunctionBody;

    if (!isOfFunctionType) {
      checkParameter(
        name,
        node.declaredFragment?.element.type,
        isNamed: node.isNamed,
        isOfOneLineClosure: isOfOneLineClosure,
      );
    }
  }

  bool _isGivenByOverride(AstNode owner) =>
      owner is MethodDeclaration &&
      owner.metadata.any((a) => a.name.name == 'override');
}
