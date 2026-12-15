## 0.0.2

- Builds for the web: where there is no FFI, `SideOutputs` opens no device
  (`open` throws a `SideOutputException` with code -1) and every tap stays in
  the engine's mix.

## 0.0.1

- `SideOutputs`: output devices besides the engine's, and taps that move a mixing
  bus onto one.
