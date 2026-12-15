import Cocoa
import FlutterMacOS

// "Open with" for OpenWithDatasource. macOS runs one copy of the app and
// sends it an open-documents Apple Event for each file opened with it, also
// those it starts with. Files that come before Dart first asks for them
// ("launchFiles") are the launch files; later ones are held until Dart
// listens ("watch"), then sent as "openFiles". An Apple Event handler, not
// the app delegate, so FlutterAppDelegate's own URL handling stays as it is.
final class OpenWithInput: NSObject {
  private var channel: FlutterMethodChannel?
  private var launchFiles: [String] = []
  private var pendingFiles: [String] = []
  private var launchAsked = false
  private var dartWatching = false

  // Called while the window's nib loads, before the launch's files arrive.
  static func register(with messenger: FlutterBinaryMessenger) {
    let input = OpenWithInput()
    let channel = FlutterMethodChannel(
      name: "vaibe_piano/open_with", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "launchFiles":
        input.launchAsked = true
        result(input.launchFiles)
      case "watch":
        input.dartWatching = true
        result(nil)
        input.sendPendingFiles()
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    input.channel = channel
    NSAppleEventManager.shared().setEventHandler(
      input,
      andSelector: #selector(handleOpenDocuments(_:withReplyEvent:)),
      forEventClass: AEEventClass(kCoreEventClass),
      andEventID: AEEventID(kAEOpenDocuments))
  }

  @objc private func handleOpenDocuments(
    _ event: NSAppleEventDescriptor, withReplyEvent reply: NSAppleEventDescriptor
  ) {
    guard let list = event.paramDescriptor(forKeyword: keyDirectObject) else { return }
    var paths: [String] = []
    for index in stride(from: 1, through: list.numberOfItems, by: 1) {
      if let text = list.atIndex(index)?.coerce(toDescriptorType: typeFileURL)?.stringValue,
        let url = URL(string: text), url.isFileURL
      {
        paths.append(url.path)
      }
    }
    if paths.isEmpty { return }

    if launchAsked {
      pendingFiles.append(contentsOf: paths)
      NSApp.activate(ignoringOtherApps: true)
      sendPendingFiles()
    } else {
      launchFiles.append(contentsOf: paths)
    }
  }

  private func sendPendingFiles() {
    guard dartWatching, let channel, !pendingFiles.isEmpty else { return }
    channel.invokeMethod("openFiles", arguments: pendingFiles)
    pendingFiles.removeAll()
  }
}
