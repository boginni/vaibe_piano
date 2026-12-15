package dev.bfranca.vaibe_piano

import android.content.Context
import android.content.pm.PackageManager
import android.media.midi.MidiDevice
import android.media.midi.MidiDeviceInfo
import android.media.midi.MidiManager
import android.media.midi.MidiOutputPort
import android.media.midi.MidiReceiver
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

// Android MIDI input for RunnerMidiDatasource, as macOS's and iOS's
// CoreMidiInput.swift: each MIDI 1.0 channel message is sent on as WinMM's
// short message (status | data1 << 8 | data2 << 16).
class AndroidMidiInput private constructor(private val manager: MidiManager?) :
    EventChannel.StreamHandler {
    private val main = Handler(Looper.getMainLooper())
    private var device: MidiDevice? = null
    private var port: MidiOutputPort? = null

    // Counts the devices asked for: a device opened after another was asked
    // for is closed at once.
    private var opening = 0

    companion object {
        fun register(context: Context, messenger: BinaryMessenger) {
            val manager =
                if (context.packageManager.hasSystemFeature(PackageManager.FEATURE_MIDI)) {
                    context.getSystemService(Context.MIDI_SERVICE) as MidiManager?
                } else {
                    null
                }
            val input = AndroidMidiInput(manager)
            MethodChannel(messenger, "vaibe_piano/midi").setMethodCallHandler { call, result ->
                when (call.method) {
                    "listDevices" -> result.success(input.listDevices())
                    else -> result.notImplemented()
                }
            }
            EventChannel(messenger, "vaibe_piano/midi/events").setStreamHandler(input)
        }
    }

    // A device's output ports are what it plays into the app.
    private fun sources(): List<MidiDeviceInfo> {
        val manager = manager ?: return emptyList()
        val devices =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                manager.getDevicesForTransport(MidiManager.TRANSPORT_MIDI_BYTE_STREAM).toList()
            } else {
                @Suppress("DEPRECATION")
                manager.devices.toList()
            }
        return devices.filter { it.outputPortCount > 0 }
    }

    private fun listDevices(): List<Map<String, String>> = sources().map { info ->
        mapOf(
            "id" to info.id.toString(),
            "name" to (info.properties.getString(MidiDeviceInfo.PROPERTY_NAME) ?: "MIDI ${info.id}"),
        )
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        close()
        val manager = manager
        val id = (arguments as? String)?.toIntOrNull()
        val info = sources().firstOrNull { it.id == id }
        if (manager == null || info == null) {
            events.error("no_device", "Device $arguments is gone", null)
            return
        }
        val asked = ++opening
        manager.openDevice(info, { opened ->
            if (opened == null) {
                events.error("android_midi", "Device $arguments could not be opened", null)
                return@openDevice
            }
            if (asked != opening) {
                opened.close()
                return@openDevice
            }
            device = opened
            port = opened.openOutputPort(0)?.also { it.connect(ShortMessageReceiver(main, events)) }
        }, main)
    }

    override fun onCancel(arguments: Any?) {
        opening++
        close()
    }

    private fun close() {
        port?.close()
        port = null
        device?.close()
        device = null
    }
}

// Reads the bytes a device sends, which may come split or batched, with
// running status; real-time and system messages are dropped.
private class ShortMessageReceiver(
    private val main: Handler,
    private val events: EventChannel.EventSink,
) : MidiReceiver() {
    private var status = 0
    private val data = IntArray(2)
    private var count = 0

    override fun onSend(msg: ByteArray, offset: Int, length: Int, timestamp: Long) {
        val messages = mutableListOf<Int>()
        for (index in offset until offset + length) {
            read(msg[index].toInt() and 0xFF, messages)
        }
        if (messages.isNotEmpty()) {
            // An event sink takes events on the main thread only.
            main.post { messages.forEach { events.success(it) } }
        }
    }

    private fun read(byte: Int, messages: MutableList<Int>) {
        if (byte >= 0xF8) {
            return
        }
        if (byte >= 0x80) {
            status = if (byte < 0xF0) byte else 0
            count = 0
            return
        }
        if (status == 0) {
            return
        }
        data[count++] = byte
        val kind = status and 0xF0
        val needed = if (kind == 0xC0 || kind == 0xD0) 1 else 2
        if (count == needed) {
            messages.add(status or (data[0] shl 8) or ((if (needed == 2) data[1] else 0) shl 16))
            count = 0
        }
    }
}
