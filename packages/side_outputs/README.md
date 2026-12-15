# side_outputs

Plays part of an audio engine's mix on another output device. An engine such as
`flutter_soloud` plays on one device; this opens others (miniaudio) and gives a
filter callback, the tap, that moves a mixing bus onto one of them.

```dart
const side = SideOutputs();
await side.open(0, 'USB headphones');
bus.filters.customFilter(0)
  ..activate()
  ..setNativeCallback(
    callbackAddress: side.filterAddress,
    userdataAddress: side.tapAddress(3),
  );
side
  ..setGain(3, 0.6)
  ..route(3, 0);
side.route(3, null); // back in the engine's own mix
```

- The tap goes last on the bus, after its effects. The bus's own volume is applied
  after its filters, so give it to the tap as its gain.
- The two devices run on different clocks: the side one is read a little faster or
  slower (up to 0.5%) to keep up, and is heard about two periods later than the
  engine's own (some 25 ms at 512 frames).
- When a side device is lost, what was routed to it is heard in the engine's mix.
- Where there is no FFI, as on the web, the same `SideOutputs` opens nothing:
  `open` throws a `SideOutputException` with code -1.
- `src/miniaudio/miniaudio.h` is miniaudio 0.11.26, unchanged (public domain or
  MIT-0).
