/// The notes held down on a key (MIDI, the computer keyboard, the mouse), not
/// heard by the microphone: what the drawing is given each frame as pitches
/// sounding. Read every frame, so nothing listens.
class KeysHeldStore {
  final Set<int> notes = {};
}
