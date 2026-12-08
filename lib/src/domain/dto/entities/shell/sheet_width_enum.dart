enum SheetWidthEnum {
  page(900),
  wide(1400),
  expand(double.infinity);

  const SheetWidthEnum(this.maxWidth);

  final double maxWidth;
}
