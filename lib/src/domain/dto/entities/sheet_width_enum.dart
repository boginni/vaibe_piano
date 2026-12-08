// How wide the sheet's lines run: as on a page, wide, or across the whole
// space. Wider fits more bars a line; narrower keeps the eye's travel short.
enum SheetWidthEnum {
  page(900),
  wide(1400),
  expand(double.infinity);

  const SheetWidthEnum(this.maxWidth);

  final double maxWidth;
}
