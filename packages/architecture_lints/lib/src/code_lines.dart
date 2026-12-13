import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/source/line_info.dart';

// The lines of a piece of code, told apart by what is on them.
class CodeLines {
  CodeLines._({required this.code, required this.blank});

  factory CodeLines.between(Token first, Token last, LineInfo lineInfo) {
    int lineOf(int offset) => lineInfo.getLocation(offset).lineNumber;
    final codeLines = <int>{};
    final commentLines = <int>{};

    for (Token? token = first; token != null; token = token.next) {
      _addLines(codeLines, token, lineOf);

      if (token != first) {
        Token? comment = token.precedingComments;
        while (comment != null) {
          _addLines(commentLines, comment, lineOf);
          comment = comment.next;
        }
      }

      if (token == last) {
        break;
      }
    }

    final allLines = lineOf(last.end) - lineOf(first.offset) + 1;

    return CodeLines._(
      code: codeLines.length,
      blank: allLines - codeLines.union(commentLines).length,
    );
  }

  factory CodeLines.of(AnnotatedNode node, LineInfo lineInfo) =>
      CodeLines.between(
        node.firstTokenAfterCommentAndMetadata,
        node.endToken,
        lineInfo,
      );

  static void _addLines(
    Set<int> lines,
    Token token,
    int Function(int offset) lineOf,
  ) {
    for (var line = lineOf(token.offset); line <= lineOf(token.end); line++) {
      lines.add(line);
    }
  }

  final int code;
  final int blank;
}
