import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/dto/entities/sound_presets/sound_preset_entity.dart';

class SoundPresetsStore extends ChangeNotifier
    implements ValueListenable<List<SoundPresetEntity>> {
  List<SoundPresetEntity> _presets = const [];

  final name = TextEditingController();

  List<SoundPresetEntity> _recent = const [];

  List<SoundPresetEntity> get presets => _presets;

  List<SoundPresetEntity> get recent => _recent;

  set recent(List<SoundPresetEntity> newRecent) {
    _recent = newRecent;
    notifyListeners();
  }

  set presets(List<SoundPresetEntity> newPresets) {
    _presets = newPresets;
    notifyListeners();
  }

  @override
  List<SoundPresetEntity> get value => _presets;

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }
}
