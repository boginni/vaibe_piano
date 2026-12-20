enum NoteEffectEnum {
  glow('shaders/note_glow.frag'),
  fire('shaders/note_fire.frag'),
  cyber('shaders/note_cyber.frag'),
  shapes('shaders/note_shapes.frag'),
  wrong('shaders/note_wrong.frag');

  const NoteEffectEnum(this.shader);

  final String shader;
}
