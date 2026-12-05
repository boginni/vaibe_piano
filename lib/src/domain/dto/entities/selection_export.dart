// The ways a selection can be exported.
enum SelectionExport {
  // Plain text, note by note and hand by hand, to read or paste into a chat.
  text,

  // The same text, asking a chat assistant for fingering in the lines
  // FingeringRepository.paste reads back.
  fingeringRequest,
}
