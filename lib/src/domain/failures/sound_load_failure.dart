import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/sound/sound_entity.dart';

class SoundLoadFailure extends Failure {
  const SoundLoadFailure(this.sound, this.error, super.stackTrace);

  final SoundEntity sound;
  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'SoundLoadFailure: ${sound.name}: $error';
}
