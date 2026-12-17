import '../../../domain/dto/entities/devices/heard_pitch_entity.dart';
import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/play_along/song_event_entity.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../devices/controllers/microphone_input_controller.dart';
import '../../sound/controllers/sound_controller.dart';
import '../../play_along/controllers/play_along_controller.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../effects/controllers/note_effects_controller.dart';
import '../../blank_sheet/controllers/blank_sheet_controller.dart';
import 'held_notes_store.dart';
import 'keys_held_store.dart';
import 'note_trail_store.dart';

class ShellPerformanceController {
  const ShellPerformanceController({
    required this.heldNotesStore,
    required this.keysHeldStore,
    required this.noteTrailStore,
    required this.soundController,
    required this.playAlongController,
    required this.blankSheetController,
    required this.noteEffectsController,
    required this.microphoneInputController,
  });

  final HeldNotesStore heldNotesStore;
  final KeysHeldStore keysHeldStore;
  final NoteTrailStore noteTrailStore;
  final SoundController soundController;
  final PlayAlongController playAlongController;
  final BlankSheetController blankSheetController;
  final NoteEffectsController noteEffectsController;
  final MicrophoneInputController microphoneInputController;

  /// A part left off the song view, or a drum, still sounds, but lights
  /// nothing; its notes still end, so none lit before it was hidden stays lit.
  void performAll(List<SongEventEntity> events) {
    if (events.isEmpty) {
      return;
    }

    final songState = playAlongController.store.state;
    final percussionParts = songState is PlayAlongStoreSuccessState
        ? songState.song.percussionParts
        : const <String>{};
    final unlitParts = {
      ...playAlongController.viewStore.state.hiddenOnSheet,
      ...percussionParts,
    };

    for (final SongEventEntity(:part, :event, :hand) in events) {
      soundController.perform(SynthChannelEntity.part(part), event);

      final isUnlitNote = event is NoteOnEvent && unlitParts.contains(part);

      if (isUnlitNote) {
        continue;
      }

      heldNotesStore.state = heldNotesStore.state.after(
        event,
        part: part,
        hand: hand,
      );

      _updateTrail(event, part);

      switch (event) {
        case NoteOnEvent(:final note, :final velocity):
          noteEffectsController.noteOn(
            note,
            strength: velocity,
            part: part,
            hand: hand,
            sound: soundController.store.characterOf(
              SynthChannelEntity.part(part),
            ),
          );
        case NoteOffEvent(:final note):
          noteEffectsController.noteOff(note, part: part);
        default:
      }
    }
  }

  void performAsPlayer(MidiEvent event, {required bool sound}) {
    if (sound) {
      soundController.performAsPlayer(event);
    }

    heldNotesStore.state = heldNotesStore.state.after(event);
    _updateTrail(event, null);
  }

  void _updateTrail(MidiEvent event, String? part) {
    final trail = noteTrailStore;

    switch (event) {
      case NoteOnEvent(:final note):
        final now = trail.now;

        trail.notes
          ..removeWhere(
            (n) => n.end != null && now - n.end! > NoteTrailStore.keep,
          )
          ..add(NoteTrailItemStore(note: note, part: part, start: now));
        trail.played();
      case NoteOffEvent(:final note):
        for (final playedNote in trail.notes.reversed) {
          final isSameKey = playedNote.note == note && playedNote.part == part;

          if (isSameKey && playedNote.end == null) {
            playedNote.end = trail.now;

            break;
          }
        }

      default:
    }
  }

  List<HeardPitchEntity> keysSounding() => [
    for (final note in keysHeldStore.notes) HeardPitchEntity.ofNote(note),
  ];

  void releaseAll() {
    soundController.releaseAll();

    playAlongController.scoringController.pedal(pressed: false);

    heldNotesStore.state = const HeldNotesStoreState.initial();
    keysHeldStore.notes.clear();
    noteEffectsController.releaseAll();
    blankSheetController.releaseAll();
    microphoneInputController.showKeys(const []);

    final now = noteTrailStore.now;

    for (final playedNote in noteTrailStore.notes) {
      playedNote.end ??= now;
    }
  }
}
