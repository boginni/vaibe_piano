import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/dto/entities/sound_presets/sound_preset_entity.dart';

class SoundPresetsStore extends ChangeNotifier
    implements ValueListenable<List<SoundPresetEntity>> {
  List<SoundPresetEntity> _presets = const [];

  final name = TextEditingController();

  List<SoundPresetEntity> get presets => _presets;

  set presets(List<SoundPresetEntity> value) {
    _presets = value;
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
