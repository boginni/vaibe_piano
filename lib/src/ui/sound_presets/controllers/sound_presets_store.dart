import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/sound_preset_entity.dart';

class SoundPresetsStore extends ChangeNotifier
    implements ValueListenable<List<SoundPresetEntity>> {
  List<SoundPresetEntity> _presets = const [];

  // The built-in presets, then the saved ones.
  List<SoundPresetEntity> get presets => _presets;

  set presets(List<SoundPresetEntity> value) {
    _presets = value;
    notifyListeners();
  }

  @override
  List<SoundPresetEntity> get value => _presets;
}
