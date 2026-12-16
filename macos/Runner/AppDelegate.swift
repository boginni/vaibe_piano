import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  // Files opened with the app go to OpenWithInput; any other URL to the
  // plugins, as FlutterAppDelegate does.
  override func application(_ application: NSApplication, open urls: [URL]) {
    let files = urls.filter { $0.isFileURL }
    OpenWithInput.current?.open(files.map { $0.path })

    let others = urls.filter { !$0.isFileURL }
    if !others.isEmpty {
      super.application(application, open: others)
    }
  }

  // Kept running with the window hidden ("Keep open"), a click on the Dock
  // icon brings it back.
  override func applicationShouldHandleReopen(
    _ sender: NSApplication, hasVisibleWindows flag: Bool
  ) -> Bool {
    if !flag {
      mainFlutterWindow?.makeKeyAndOrderFront(nil)
    }
    return true
  }

  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }
}
