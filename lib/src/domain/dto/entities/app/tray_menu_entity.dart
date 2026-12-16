/// The words on the tray icon, in the player's language.
class TrayMenuEntity {
  const TrayMenuEntity({
    required this.tooltip,
    required this.open,
    required this.quit,
  });

  final String tooltip;
  final String open;
  final String quit;
}
