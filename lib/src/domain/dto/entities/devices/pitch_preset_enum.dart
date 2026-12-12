import 'pitch_settings_entity.dart';

// Pitch detection set up for what is played near the microphone.
enum PitchPresetEnum {
  oneNote(PitchSettingsEntity()),

  // Soft and loud bows, with some noise in the tone.
  violin(PitchSettingsEntity(minClarity: 0.75, gateDecibels: 25)),
  doubleStops(PitchSettingsEntity(gateDecibels: 25, maxNotes: 2)),

  // Breath in the tone, and slides and vibrato to steady.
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

  // Plucked notes fade from the start: they are followed further down.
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

  // The one these settings are, null once changed by hand.
  static PitchPresetEnum? of(PitchSettingsEntity settings) =>
      values.where((preset) => preset.settings == settings).firstOrNull;
}
