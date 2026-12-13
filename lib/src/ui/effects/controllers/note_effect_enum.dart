/// What is drawn where a note is played, a shader each. A new effect is a
/// shader taking the same uniforms (shaders/note_struck.frag) and a value here.
enum NoteEffectEnum {
  struck('shaders/note_struck.frag'),
  wrong('shaders/note_wrong.frag');

  const NoteEffectEnum(this.shader);

  final String shader;
}
