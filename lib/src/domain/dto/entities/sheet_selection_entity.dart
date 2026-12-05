// A span of a song chosen on its sheet: the notes of `parts` that start from
// `from` up to `until` (excluded), in quarter notes. Today the loop is the
// only selection.
class SheetSelectionEntity {
  const SheetSelectionEntity({
    required this.from,
    required this.until,
    required this.parts,
  });

  final double from;
  final double until;
  final Set<String> parts;
}
