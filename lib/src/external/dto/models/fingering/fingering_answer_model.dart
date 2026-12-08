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
    var found = 0;
    for (final line in request.lines) {
      final given = answers[line.answerKey];
      if (given != null) {
        found++;
      }
      final read = given == null || given.length != 1
          ? null
          : _read(given.single, line, request.mode);
      if (read == null) {
        failed.add(line);
      } else {
        fingers.addAll(read);
      }
    }
    return FingeringAnswerModel(
      fingers: fingers,
      found: found,
      failed: failed,
    );
  }

  static Map<String, String>? _read(
    String given,
    FingeringLineModel line,
    FingeringRequestModeEnum mode,
  ) {
    final words = given.trim().isEmpty
        ? const <String>[]
        : given.trim().split(RegExp(r'\s+'));
    if (words.length != line.items.length) {
      return null;
    }
    final found = <String, String>{};
    for (final (i, item) in line.items.indexed) {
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
          final pitches = parts[0].split('+').map(_pitch).toList();
          if (pitches.length != item.pitches.length) {
            return null;
          }
          for (final (k, pitch) in pitches.indexed) {
            if (pitch != item.pitches[k]) {
              return null;
            }
          }
          fingers = parts[1];
      }
      final each = fingers.split('+');
      if (each.length != item.keys.length || !each.every(_finger.hasMatch)) {
        return null;
      }
      for (final (k, key) in item.keys.indexed) {
        found[key] = each[k];
      }
    }
    return found;
  }

  static int? _pitch(String name) {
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
