import 'pitch_settings_entity.dart';

enum PitchPresetEnum {
  oneNote(PitchSettingsEntity()),

  /// MEASURED: tuned for soft and loud bows, with noise in the tone.
  violin(PitchSettingsEntity(minClarity: 0.75, gateDecibels: 25)),
  doubleStops(PitchSettingsEntity(gateDecibels: 25, maxNotes: 2)),

  /// MEASURED: tuned for breath in the tone, and slides and vibrato.
  voice(
    PitchSettingsEntity(
      minClarity: 0.7,
      gateDecibels: 25,
      gateSeconds: 1.5,
      maxJumpCents: 200,
      jumpWindows: 3,
      median: 5,
    ),
  ),

  /// MEASURED: plucked notes fade at once, so they are followed further down.
  guitar(
    PitchSettingsEntity(minClarity: 0.75, gateDecibels: 30, gateSeconds: 2),
  ),
  pianoChords(
    PitchSettingsEntity(
      gateDecibels: 30,
      gateSeconds: 2,
      maxNotes: 6,
      minStrength: 0.35,
    ),
  );

  const PitchPresetEnum(this.settings);

  final PitchSettingsEntity settings;

  /// Returns the preset [settings] match, null for custom ones.
  static PitchPresetEnum? of(PitchSettingsEntity settings) =>
      values.where((preset) => preset.settings == settings).firstOrNull;
}
