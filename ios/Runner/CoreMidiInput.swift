import CoreMIDI
import Flutter

// CoreMIDI input for RunnerMidiDatasource: a copy of macOS's
// (macos/Runner/CoreMidiInput.swift) but for its import. Dart FFI can't take
// CoreMIDI's callback: its event list is only valid during the call, on
// CoreMIDI's own thread. So it is read here and each MIDI 1.0 channel message is sent on as
// WinMM's short message (status | data1 << 8 | data2 << 16).
final class CoreMidiInput: NSObject, FlutterStreamHandler {
  private var client = MIDIClientRef()
  private var port = MIDIPortRef()
  private var source = MIDIEndpointRef()

  static func register(with messenger: FlutterBinaryMessenger) {
    let input = CoreMidiInput()
    // A process sees devices plugged in after launch only once it is a
    // CoreMIDI client, so the client lives as long as the app.
    MIDIClientCreateWithBlock("Vaibe Piano" as CFString, &input.client, nil)
    FlutterMethodChannel(name: "vaibe_piano/midi", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        switch call.method {
        case "listDevices": result(input.listDevices())
        default: result(FlutterMethodNotImplemented)
        }
      }
    FlutterEventChannel(name: "vaibe_piano/midi/events", binaryMessenger: messenger)
      .setStreamHandler(input)
  }

  private func listDevices() -> [[String: String]] {
    (0..<MIDIGetNumberOfSources()).compactMap { index in
      let endpoint = MIDIGetSource(index)
      var id: MIDIUniqueID = 0
      guard MIDIObjectGetIntegerProperty(endpoint, kMIDIPropertyUniqueID, &id) == noErr
      else { return nil }
      return ["id": String(id), "name": name(of: endpoint)]
    }
  }

  private func name(of endpoint: MIDIEndpointRef) -> String {
    var name: Unmanaged<CFString>?
    if MIDIObjectGetStringProperty(endpoint, kMIDIPropertyDisplayName, &name) == noErr,
      let name = name
    {
      return name.takeRetainedValue() as String
    }
    return "MIDI \(endpoint)"
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    close()
    guard let deviceId = arguments as? String, let uniqueId = MIDIUniqueID(deviceId) else {
      return FlutterError(code: "bad_device", message: "No device id", details: nil)
    }
    var object = MIDIObjectRef()
    var type = MIDIObjectType.other
    guard MIDIObjectFindByUniqueID(uniqueId, &object, &type) == noErr,
      type == .source || type == .externalSource
    else {
      return FlutterError(code: "no_device", message: "Device \(deviceId) is gone", details: nil)
    }
    source = object

    var status = client == 0 ? kMIDINotPermitted : noErr
    if status == noErr {
      status = MIDIInputPortCreateWithProtocol(
        client, "Vaibe Piano input" as CFString, ._1_0, &port
      ) { eventList, _ in
        let messages = CoreMidiInput.shortMessages(eventList)
        if !messages.isEmpty {
          // An event sink takes events on the main thread only.
          DispatchQueue.main.async { messages.forEach { events($0) } }
        }
      }
    }
    if status == noErr {
      status = MIDIPortConnectSource(port, source, nil)
    }
    if status != noErr {
      close()
      return FlutterError(code: "core_midi", message: "CoreMIDI returned \(status)", details: nil)
    }
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    close()
    return nil
  }

  private func close() {
    if port != 0 {
      MIDIPortDisconnectSource(port, source)
      MIDIPortDispose(port)
      port = 0
    }
    source = 0
  }

  // Words in a Universal MIDI Packet, by its type (the top 4 bits).
  private static let umpLengths = [1, 1, 1, 2, 2, 4, 1, 1, 2, 2, 2, 3, 3, 4, 4, 4]

  private static func shortMessages(_ eventList: UnsafePointer<MIDIEventList>) -> [Int] {
    var messages: [Int] = []
    for packet in eventList.unsafeSequence() {
      let words = Array(packet.words())
      var index = 0
      while index < words.count {
        let word = words[index]
        let type = word >> 28
        // Universal MIDI Packet type 2: a MIDI 1.0 channel voice message.
        if type == 0x2 {
          let status = Int((word >> 16) & 0xFF)
          let data1 = Int((word >> 8) & 0x7F)
          let data2 = Int(word & 0x7F)
          messages.append(status | data1 << 8 | data2 << 16)
        }
        index += umpLengths[Int(type)]
      }
    }
    return messages
  }
}
