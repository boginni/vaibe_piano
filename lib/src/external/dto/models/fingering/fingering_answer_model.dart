import '../../../../domain/dto/entities/play_along/fingering_request_mode_enum.dart';
import 'fingering_request_model.dart';

class FingeringAnswerModel {
  const FingeringAnswerModel({
    required this.fingers,
    required this.found,
    required this.failed,
  });

  final Map<String, String> fingers;

  final int found;

  final List<FingeringLineModel> failed;

  int get notes => fingers.length;

  static final _header = RegExp(
    r'^[\s#*_`>]*fingering[\s*_:`]*$',
    caseSensitive: false,
  );
  static final _line = RegExp(r'^[\s\-*•>`]*(.+?)\s*:\s*(.*?)[\s`]*$');
  static final _finger = RegExp(r'^[1-5]$');
  static final _note = RegExp(r'^([A-G])(##|#|bb|b|x|♯|♭)?(-?\d)$');

  factory FingeringAnswerModel.check(
    String answer,
    FingeringRequestModel request,
  ) {
    final lines = answer.split('\n');
    final header = lines.lastIndexWhere(_header.hasMatch);

    final answers = <String, List<String>>{};

    for (final line in header < 0 ? lines : lines.sublist(header + 1)) {
      final match = _line.firstMatch(line);

      if (match != null) {
        (answers[match[1]!.trim().replaceAll(RegExp(r'\s+'), ' ')] ??= []).add(
          match[2]!,
        );
      }
    }

    final fingers = <String, String>{};

    final failed = <FingeringLineModel>[];

    var foundCount = 0;

    for (final line in request.lines) {
      final givenAnswers = answers[line.answerKey];

      if (givenAnswers != null) {
        foundCount++;
      }

      final read = givenAnswers == null || givenAnswers.length != 1
          ? null
          : _readLine(givenAnswers.single, line, request.mode);

      if (read == null) {
        failed.add(line);
      } else {
        fingers.addAll(read);
      }
    }

    return FingeringAnswerModel(
      fingers: fingers,
      found: foundCount,
      failed: failed,
    );
  }

  static Map<String, String>? _readLine(
    String givenAnswer,
    FingeringLineModel line,
    FingeringRequestModeEnum mode,
  ) {
    final words = givenAnswer.trim().isEmpty
        ? const <String>[]
        : givenAnswer.trim().split(RegExp(r'\s+'));

    if (words.length != line.items.length) {
      return null;
    }

    final fingersByNote = <String, String>{};

    for (var i = 0; i < line.items.length; i++) {
      final fingeringItem = line.items[i];

      final word = words[i];
      final String fingers;

      switch (mode) {
        case FingeringRequestModeEnum.normal:
          fingers = word;
        case FingeringRequestModeEnum.safe:
          final parts = word.split('=');

          if (parts.length != 2) {
            return null;
          }

          final pitches = parts[0].split('+').map(_readPitch).toList();

          if (pitches.length != fingeringItem.pitches.length) {
            return null;
          }

          for (var i = 0; i < pitches.length; i++) {
            if (pitches[i] != fingeringItem.pitches[i]) {
              return null;
            }
          }

          fingers = parts[1];
      }

      final each = fingers.split('+');

      final isFingerPerNote =
          each.length == fingeringItem.keys.length &&
          each.every(_finger.hasMatch);

      if (isFingerPerNote == false) {
        return null;
      }

      for (var i = 0; i < fingeringItem.keys.length; i++) {
        fingersByNote[fingeringItem.keys[i]] = each[i];
      }
    }

    return fingersByNote;
  }

  static int? _readPitch(String name) {
    final match = _note.firstMatch(name.trim());

    if (match == null) {
      return null;
    }

    final alter = switch (match[2]) {
      '##' || 'x' => 2,
      '#' || '♯' => 1,
      'b' || '♭' => -1,
      'bb' => -2,
      _ => 0,
    };

    return (int.parse(match[3]!) + 1) * 12 +
        const [0, 2, 4, 5, 7, 9, 11]['CDEFGAB'.indexOf(match[1]!)] +
        alter;
  }
}
