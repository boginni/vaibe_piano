import '../../../domain/dto/entities/midi_shortcuts/midi_shortcut_enum.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_shortcuts_entity.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_trigger_entity.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_trigger_kind_enum.dart';
import '../../../domain/dto/entities/midi_shortcuts/sound_shortcut_entity.dart';

class MidiShortcutsModel extends MidiShortcutsEntity {
  const MidiShortcutsModel({super.actions, super.sounds});

  /// What was saved before any input could be a hot key has no 'actions': each
  /// action held its note alone.
  factory MidiShortcutsModel.fromJson(Map<String, dynamic> json) {
    final actions = json['actions'] as Map<String, dynamic>? ?? json;
    final sounds = (json['sounds'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();

    return MidiShortcutsModel(
      actions: {
        for (final action in MidiShortcutEnum.values)
          action: ?_triggerFromJson(actions[action.name]),
      },
      sounds: [
        for (var i = 0; i < sounds.length; i++)
          SoundShortcutEntity(
            id: i,
            trigger: _triggerFromJson(sounds[i]['trigger']),
            soundId: sounds[i]['sound_id'] as String?,
            soundName: sounds[i]['sound_name'] as String?,
            preset: sounds[i]['preset'] as String?,
          ),
      ],
    );
  }

  static MidiTriggerEntity? _triggerFromJson(Object? json) => switch (json) {
    final int note => MidiTriggerEntity.note(note),
    {'kind': final String kind, 'number': final int number} =>
      switch (MidiTriggerKindEnum.values.asNameMap()[kind]) {
        MidiTriggerKindEnum.note => MidiTriggerEntity.note(number),
        MidiTriggerKindEnum.controller => MidiTriggerEntity.controller(number),
        MidiTriggerKindEnum.program => MidiTriggerEntity.program(
          number,
          bank: json['bank'] as int? ?? 0,
        ),
        null => null,
      },
    _ => null,
  };

  static Map<String, dynamic> toJson(MidiShortcutsEntity shortcuts) => {
    'actions': {
      for (final actionTrigger in shortcuts.actions.entries)
        actionTrigger.key.name: _triggerJson(actionTrigger.value),
    },
    'sounds': [for (final sound in shortcuts.sounds) _soundJson(sound)],
  };

  static Map<String, dynamic> _soundJson(SoundShortcutEntity sound) {
    final trigger = sound.trigger;

    return {
      if (trigger != null) 'trigger': _triggerJson(trigger),
      'sound_id': sound.soundId,
      'sound_name': sound.soundName,
      'preset': sound.preset,
    };
  }

  static Map<String, dynamic> _triggerJson(MidiTriggerEntity trigger) => {
    'kind': trigger.kind.name,
    'number': trigger.number,
    'bank': trigger.bank,
  };
}
