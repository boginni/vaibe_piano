// How the answer to a fingering request is written.
enum FingeringRequestModeEnum {
  // Only the fingers, one per note in the order asked: the fewest tokens.
  normal,

  // Each note with its finger (G5=3), so a slip can be caught: for hard
  // passages, and to ask again for lines that didn't fit.
  safe,
}
