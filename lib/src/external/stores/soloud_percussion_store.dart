import 'package:flutter_soloud/flutter_soloud.dart';

import '../../domain/dto/entities/metronome/percussion_enum.dart';

class SoloudPercussionStore {
  Bus? bus;
  final Map<PercussionEnum, AudioSource> sources = {};
}
