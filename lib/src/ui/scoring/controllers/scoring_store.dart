import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/scoring/score_attempt_entity.dart';

class ScoringStore extends ChangeNotifier {
  List<ScoreAttemptEntity> _attempts = const [];
  Failure? _failure;

  /// The attempts saved of the song open, latest first.
  List<ScoreAttemptEntity> get attempts => _attempts;

  set attempts(List<ScoreAttemptEntity> value) {
    _attempts = value;
    notifyListeners();
  }

  Failure? get failure => _failure;

  set failure(Failure? value) {
    _failure = value;
    notifyListeners();
  }
}
