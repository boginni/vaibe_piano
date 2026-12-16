class TrayStore {
  /// The icon is up and closing the window hides it.
  bool running = false;

  /// Quit was picked on the icon: the request to quit that follows quits.
  bool quitting = false;
}
