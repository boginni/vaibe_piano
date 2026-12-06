# Pending harness fixes

## 0001-state-and-widget-variables

Done: CLAUDE.md's UI feature rules say the proposal's After (store holds every
state and controller needed to restore a widget, the small-widget exception tied
to the store, nested item stores, "when unsure, ask"). The preset-name dialog's
`TextEditingController` and its blank-name check moved from
`SoundPresetsComponent` to `SoundPresetsStore.name` and
`SoundPresetsController.startNaming`/`save`, with controller tests.

Left for the user to decide:
- **The sheet's scroll position.** `PlayAlongSheetComponent` scrolls its lines in
  a `SingleChildScrollView` with no `ScrollController`, so the position lives in
  the framework and resets when the sheet is rebuilt (another song, loading). If
  it should come back as the player left it (per song, like the zoom), the
  controller belongs in `PlayAlongViewStore` and the offset in
  `SongPlaceRepository`. Not changed: unsure whether it is wanted.
- **Stores are never disposed.** `PianoRoute` creates the stores and nothing
  calls their `dispose`, so `SoundPresetsStore.dispose` (which disposes the name
  controller) never runs. They live as long as the app's only route today.
- **Kept under the small-widget exception:** `PlayAlongSheetComponent`'s
  `Ticker` (drives `PlayAlongCursorStore`) and `PianoKeyboardWidget`'s map of
  which key each pointer is on (the pressed notes are in `PianoStore`). Ask if
  either should move.

Verification was blocked by something outside this fix: `flutter analyze` reports
5 errors and 3 test files fail to compile because `../music_lib`'s `sheet_music`
has no `ScoreViewOptionsEntity.hiddenStaves`, which `PlayAlongController` uses
(the same with this change stashed). The other tests pass (97), including the new
sound-presets controller tests. The dialog itself is not covered by a widget test.

## 0002-store-states-and-constructors

Done: CLAUDE.md's UI feature rules say the proposal's After (a state is a screen,
paired with one component; stores with states start in `initial`; plain fields
beside the states, fields only for a single screen; constructors run no logic;
one component per state, one state per component), with this project's stores as
examples.

Refactored:
- `MidiInputStore` (initial/success/failure, all building `MidiInputComponent`),
  `AudioOutputStore` (unavailable/ready/failure, all building
  `AudioOutputMenuComponent`) and `MetronomeStore` (stopped/running, both building
  `MetronomeComponent`) are now stores of fields with no sealed state; the page
  listens with `ListenableBuilder`. `AudioOutputStore.listed` replaces the
  `unavailable` state (the menu is off until the outputs were asked for once).
- `PlayAlongStore` starts in `initial` (was `closed`); closing a song goes back to
  it.
- `PianoStore`'s `initial` builds a blank frame instead of sharing
  `PianoLoadingComponent` with `loading`.
- Constructors: `MidiShortcutsStoreState.byNote` is a `late final` field instead of
  being built in the constructor's initializer list; `_KeyLayout.whiteWidth` is a
  getter; `MidiDatasource.forThisPlatform` is a static method instead of a factory.

Left for the user to decide:
- **Parsing factories vs. the lints.** `TimingModel.fromJson`,
  `ScoreModel.fromJson` and its staff/element/note models, `SongModel.fromSheetJson`,
  `MusicXmlSongModel.fromXml`, `MusicXmlPartModel.fromXml`,
  `FingeringAnswerModel.check` and `FingeringRequestModel.fromSong` are factory
  constructors that parse and compute. Turning them into static methods trips
  `prefer_constructors_over_static_methods` from music_transcriber's lints. Either
  drop that lint here (and in music_transcriber) and make them static methods, or
  write in the rule that a pure decoding factory of a DTO is allowed.
- **Copied packages.** `Result.failureFromCatch` (`error_handler_with_result`)
  branches in a factory constructor. The package is copied from music_transcriber,
  so it should change there first.
- **Defaults in initializer lists.** `PlayAlongStepEntity` sets `right`/`left` to
  `notes` with `??`, and `PianoStoreState.ready` builds the default controls map:
  kept as assigning defaults, not logic. Ask if they should become required.
- **Inline state widgets.** In `PianoPage`, `PlayAlongStore`'s `loading` and `ready`
  build inline widgets rather than their own `PlayAlong…Component`, and the top
  bar's instrument menu and controls panel build a disabled component for every
  state but `ready`. Not changed.
- **Naming.** `PlayAlongViewStoreState` and `MidiShortcutsStoreState` are not sealed
  states but one immutable value of fields; a name without `State` (say
  `PlayAlongViewEntity`) would read clearer. Not renamed.

Verification: `flutter analyze` reports only the errors from `../music_lib`'s
missing `ScoreViewOptionsEntity.hiddenStaves` (and three old deprecation infos), as
before this fix. 97 tests pass; the same 3 test files as before don't compile for
that reason, and they are the ones covering this change (`piano_controller_test`,
`piano_page_test`, `play_along_controller_test`), so the refactor of the devices
and metronome stores and of the page is not exercised by tests yet. Nothing was
played by hand.
