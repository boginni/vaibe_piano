import Cocoa
import FlutterMacOS

// "Open with" for OpenWithDatasource. macOS runs one copy of the app and
// sends it the files opened with it, also those it starts with, through
// AppDelegate's application(_:open:), which resolves them to paths (they come
// as bookmarks, not file URLs). The ones it starts with arrive just before
// the app finishes launching, which can be after Dart first asks for them
// ("launchFiles"), so that answer waits for didFinishLaunchingNotification
// (AppDelegate's applicationDidFinishLaunching isn't called). AppKit may
// hand the same launch file over twice: it is kept once. Later ones
// are held until Dart listens ("watch"), then sent as "openFiles".
final class OpenWithInput: NSObject {
  static var current: OpenWithInput?

  private var channel: FlutterMethodChannel?
  private var launchFiles: [String] = []
  private var pendingFiles: [String] = []
  private var launchFinished = false
  private var launchAnswer: FlutterResult?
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
        if input.launchFinished {
          input.answerLaunchFiles(result)
        } else {
          input.launchAnswer = result
        }
      case "watch":
        input.dartWatching = true
        result(nil)
        input.sendPendingFiles()
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    input.channel = channel
    current = input
    NotificationCenter.default.addObserver(
      input, selector: #selector(finishLaunching),
      name: NSApplication.didFinishLaunchingNotification, object: nil)
  }

  @objc private func finishLaunching() {
    launchFinished = true
    if let answer = launchAnswer {
      launchAnswer = nil
      answerLaunchFiles(answer)
    }
  }

  func open(_ paths: [String]) {
    let known = Set(launchFiles + pendingFiles)
    let paths = paths.filter { !known.contains($0) }
    if paths.isEmpty { return }

    if launchAsked {
      pendingFiles.append(contentsOf: paths)
      NSApp.activate(ignoringOtherApps: true)
      sendPendingFiles()
    } else {
      launchFiles.append(contentsOf: paths)
    }
  }

  private func answerLaunchFiles(_ result: FlutterResult) {
    launchAsked = true
    result(launchFiles)
    launchFiles.removeAll()
  }

  private func sendPendingFiles() {
    guard dartWatching, let channel, !pendingFiles.isEmpty else { return }
    channel.invokeMethod("openFiles", arguments: pendingFiles)
    pendingFiles.removeAll()
  }
}
