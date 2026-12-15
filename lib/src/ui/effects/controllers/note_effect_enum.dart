/// What is drawn where a note is played, a shader each: one per style the
/// player picks, and the wrong note's. A new one is a shader taking the same
/// uniforms (shaders/note_glow.frag) and a value here.
enum NoteEffectEnum {
  glow('shaders/note_glow.frag'),
  fire('shaders/note_fire.frag'),
  cyber('shaders/note_cyber.frag'),
  shapes('shaders/note_shapes.frag'),
  wrong('shaders/note_wrong.frag');

  const NoteEffectEnum(this.shader);

  final String shader;
}
