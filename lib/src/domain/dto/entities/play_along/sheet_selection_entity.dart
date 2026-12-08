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
