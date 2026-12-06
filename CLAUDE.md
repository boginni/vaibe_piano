# CLAUDE.md

Rules for changing code in this repository. The app follows the architecture of
`music_transcriber` (`~/StudioProjects/music_transcriber`), which is the reference for
the rules below. **Where the code and these rules disagree, the rules win. Don't fix
that gap on the side of another task:** point it out and let the user decide (see
"Open follow-ups").

## Project

Vaibe Piano is a desktop virtual piano.
- **Input:** a MIDI keyboard, the computer keyboard (A–; as one octave from middle C,
  space as the sustain pedal), or the mouse.
- **Sound:** a SoundFont (`.sf2`, e.g. FluidR3) the player chooses from the instrument
  menu and that is kept between runs (`SoundFontFileDatasource`, `shared_preferences`),
  rendered with `dart_melty_soundfont` and played through `flutter_soloud`. Until one
  is chosen, or when it can't be read, only the built-in synth piano plays.
- **Also:** a choice of audio output, a metronome, recording of held notes, and a
  play-along: a score waits on each note or chord until it is played. Scores come from
  MusicXML (`.mxl`, `.musicxml`, `.xml`) or music_transcriber's `sheet.json`.
- **Platform:** Linux, Windows and macOS desktop. MIDI comes, behind `MidiDatasource`
  (`forThisPlatform`), from the ALSA sequencer through the `aconnect`/`aseqdump`
  command-line tools on Linux, from WinMM through FFI (`win32`) on Windows, and from
  CoreMIDI on macOS, read in the runner (`macos/Runner/CoreMidiInput.swift`, as WinMM
  short messages over a platform channel: CoreMIDI's callback can't go through FFI).
  No plugin is needed. The Windows build can only be made on Windows
  (`flutter build windows`), the macOS one on a Mac; `install.sh` is Linux only,
  `install_macos.sh` installs into `~/Applications` or makes a `.dmg`. The macOS app
  isn't sandboxed, so recent songs reopen by path.

Domain vocabulary is **English**, with music and MIDI terms (`note`, `velocity`, `sustain`,
`pitch bend`, `control change`, `instrument`, `metronome`, `step`).

## Commands

```bash
flutter pub get                 # also generates app_l10n's git-ignored *.g.dart
flutter analyze                 # clean today
flutter test                    # 161 tests, all passing today
flutter run -d linux
cd packages/app_l10n && flutter gen-l10n   # after changing the .arb files
./install.sh                    # build and install into ~/.local (app menu entry)
./install.sh --uninstall
flutter run -d macos
./install_macos.sh              # build and install into ~/Applications
./install_macos.sh --dmg        # build/Vaibe Piano.dmg, to install on another Mac
./install_macos.sh --uninstall
```

Verify every change with `flutter analyze` and the tests; say when a change isn't
exercised by tests.

## Real-time audio comes first

A piano is judged by latency and by notes that never get stuck. These rules outrank the
architecture rules where they conflict:
- **The hot path stays synchronous:** a key press or MIDI event to `noteOn`. Don't put
  `Future`s, `Result` wrapping, logging, allocation-heavy work or `notifyListeners`
  storms between an event and the sound. Repository methods on that path return `void`
  and can't fail in a way the caller handles. Their failures surface once, at
  instrument load or output selection.
- **No stuck notes:** losing a device, switching an instrument or an output, or closing
  the app releases every held and sustained note, the pedal and the pitch bend
  (`PianoRepository.releaseAll`, called from `PianoController.releaseAll` and
  `AppController.close`).
- **Slow work happens off the hot path:** listing audio outputs can stall playback, so
  it runs on demand, never on a timer.
- **Measure before keeping.** A change to the synth, the voices or the event path is
  checked by playing it (a fast trill, a held chord with the pedal, an instrument switch
  mid-chord), not just by tests.

## Target architecture

Same layers and patterns as `music_transcriber`. Read its `CLAUDE.md` and, for each
pattern, the hand-written code it names as the reference (`ui/projects`, `ui/history`,
`domain`, `external`, `packages/`).

```
lib/main.dart                      bootstrap only
lib/src/domain/                    entities, params, repository interfaces, failures. Pure Dart.
lib/src/external/                  datasources (aconnect/aseqdump, WinMM, SoLoud, SoundFont), repository impls
lib/src/ui/                        app/ (composition root, routes), one folder per feature
packages/                          workspace packages, each exportable as is
test/src/                          mirrors lib/src/
```

### Layer rules (non-negotiable)

- `ui` imports only `domain` and workspace packages, never `external/`. Sole exception:
  `ui/app/app_dependencies.dart` (composition root).
- `domain` never imports `external/`, `ui/` or Flutter.
- `external` implements domain contracts and is the only layer touching SDKs and I/O:
  `Process` (aconnect/aseqdump), WinMM (`win32`), `flutter_soloud`, `dart_melty_soundfont`, files.
  Static or singleton SDK calls (`SoLoud.instance`) go behind a class.
- `dart:io` and platform specifics (ALSA, PipeWire, WinMM) live only in `external/`
  datasources. Paths may use `/` or `\`.
- Constructor parameters are interface types, never `*Impl`.

### Repository chain

```
domain/repositories/x_repository.dart          abstract interface class XRepository
external/datasources/x_datasource.dart         class XDatasource { ... }   // throws
external/repositories/x_repository_impl.dart   catches, returns Result<T>
```
- **Repositories own business logic and composition.** There is no use-case layer.
  The sustain-pedal rules in `PianoRepositoryImpl` are the core business logic: keep
  them in one place, pure and unit-tested.
- **Datasources are the backend:** all I/O happens there and nowhere else.
- **Failures:** methods off the hot path (load an instrument, list devices, pick an
  output) return `Future<Result<T>>` from `error_handler_with_result`. New failures
  extend `Failure` and set `isFatal`. Error text shown to the user comes from l10n,
  never from `'Could not …: $e'` strings built in a controller.
- **Streams** (MIDI events, device lists): the repository owns the subscription, as in
  music_transcriber's `ServerRepositoryImpl.watchStatus`. It exposes
  `watch(onEvent)` and `stopWatching()`, so controllers hold no subscriptions.

### UI feature

Layout per feature: `ui/<feature>/<feature>_route.dart`, `controllers/`, `pages/`,
`components/`.
- `XStore extends ChangeNotifier implements ValueListenable<XStoreState>`, with a
  **sealed** `XStoreState` and a factory constructor per state (`PianoStore`,
  `PlayAlongStore`).
- **A state is a screen, not a variant** (the Cubit pattern, without the package).
  Each state is one distinct thing the page shows, paired with its own component:
  `initial`, `loading`, `empty`, `success`/`ready`, `failure`, plus a domain state
  only when the page truly looks different. `PianoStore`: `initial` (a blank frame),
  `loading` (`PianoLoadingComponent`), `failure` (`PianoFailureComponent`), `ready`
  (`PianoReadyComponent`). Data lives only in the state where it exists
  (`PianoStoreReadyState.instruments`, `PlayAlongStoreReadyState.song`), so nothing
  is `late` or nullable waiting for a load: "the song is null" can't happen. Never
  split one screen into several states that build the same component with small
  changes (a `running` and a `stopped` metronome, a `listening` song, an
  instrument loading inside the ready piano): that difference is data inside the
  state (`PlayAlongStoreReadyState.listening`,
  `PianoStoreReadyState.loadingInstrument`, a mode enum) or a nested store. Two
  states that build the same component are one state.
- **A store with states always starts in `initial`**
  (`XStoreState _state = XStoreState.initial();`), the page before the controller
  has acted: an empty form, a blank frame on a page that loads on open
  (`PianoStore`), no song open (`PlayAlongStore`, which closing a song goes back
  to). Only the controller moves it on (`init()` → `loading` → `ready` / `empty` /
  `failure`).
- **Plain fields sit next to the states** (MobX-style observable fields with
  `notifyListeners`, without the package) for what exists whatever the state is: the
  open panel, a filter, form controllers (`SoundPresetsStore.name`). A value that
  only exists once loaded goes in its state instead. A store whose page section has a
  single screen has fields only, no sealed state, and the page listens with a
  `ListenableBuilder`: `MidiInputStore` (`status`, `failure`), `AudioOutputStore`
  (`listed`, `outputs`, `selected`, `failure`), `MetronomeStore` (`settings`,
  `running`, `beat`, `following`), `PianoViewStore`, `SoundPresetsStore`,
  `PlayAlongRecentStore`, `PlayAlongCursorStore`. Fields that are read and kept
  together may be one immutable value with `copyWith` (`PlayAlongViewStore`,
  `MidiShortcutsStore`); that is still fields, not a state. Don't invent `initial` /
  `success` just to have a pair; add the sealed state when a second screen appears.
- **Constructors run no logic**, in any class (stores, controllers, routes,
  repositories, datasources, widgets, entities): they only assign fields and create
  the objects the class owns in field initializers (`SoundPresetsStore.name`,
  `PianoRoute`'s `late final` stores). No loading, I/O, subscriptions, listeners,
  `init()` calls, computation or branching; that starts in an explicit method
  (`controller.init()`, called by the page after the first frame). A value derived
  from the fields is a getter, or a `late final` field when it is read on the hot
  path (`MidiShortcutsStoreState.byNote`). Picking an implementation is a static
  method, not a factory (`MidiDatasource.forThisPlatform`).
- **The store holds all state** that affects what the player sees or submits: pressed
  notes, pedal, controls, the selected instrument and output, errors, text typed (a
  preset's name), and any controller (`TextEditingController`, `ScrollController`,
  `AnimationController`, `FocusNode`…) needed to restore the widget as the player left
  it. The deciding question is the effect, not the type. The store creates and
  disposes those controllers (`SoundPresetsStore.name`); reading and checking what was
  typed is the controller's. Pages and components keep no variables of their own.
- **A small widget may keep a controller that only animates what the store already
  says**, never the state itself: `PlayAlongSheetComponent`'s `Ticker` moves the cursor
  held in `PlayAlongCursorStore`; `PianoKeyboardWidget` tracks which key each pointer
  is on while it is down, the notes pressed being in `PianoStore`.
- **Per-item state goes in nested stores.** A store (or its ready state) holds a list
  of item stores, each with its own `isExpanded` (say, a `RecentSongItemStore` per song
  in `PlayAlongRecentStore`), and its controller too when that matters.
- When unsure, ask.
- **Controllers are `const`, stateless plain classes:** only `final` injected
  dependencies. No mutable fields, timers or subscriptions. Timers (device scan,
  metronome) live in a repository or datasource.
- On failure: `store.state = XStoreState.failure(result.failure); result.failure.throwError();`,
  or, in a store of fields, `store.failure = result.failure;` before throwing.
  Never swallow errors.
- `XPage` is a `StatefulWidget` that calls `controller.init()` in a post-frame callback,
  then switches exhaustively over the state (`ValueListenableBuilder` /
  `ListenableBuilder`): one component per state, one state per component.
  Its `State` holds no state of the page's: only what ties it to the framework (the
  `AppLifecycleListener` that keeps the place before quitting).
- Keyboard handling maps keys to controller calls; the key-to-note map is data, not
  widget logic.
- Naming: `XComponent` is a section owned by one page; `XWidget` is a small reusable
  piece (`PianoKeyboardWidget` is a design-system candidate).
- Features: `piano` (the route, page and keyboard), `devices` (MIDI input and audio
  output), `metronome`, `play_along`, `midi_shortcuts` and `sound_presets`.
  `PianoController` orchestrates the others through child controllers, as
  music_transcriber's `ProjectsController` does with `server_status`. It feeds the
  player's notes and releases to the play-along after the sound.
- Play-along: `PlayAlongRepositoryImpl` holds the waiting rules (pure, unit-tested);
  `PlayAlongStepModel` turns a score into steps. The cursor moves every frame, so it
  lives in `PlayAlongCursorStore` (the sheet's `ScorePlayhead`), driven by a `Ticker` in
  `PlayAlongSheetComponent`, never through `PlayAlongStore`. How the sheet is shown
  (note names, as letters or do re mi, zoom with Ctrl +/−/0, and lines down the page
  or one line scrolled sideways, `horizontal`, and which hands' staves are shown,
  `hiddenHands`, by the same top-staff rule as the steps) is in
  `PlayAlongViewStore`, as music_transcriber's `SheetViewStore` does; each song
  keeps its own (see "Where practice was left").
- Listening: the song plays the chosen parts from the cursor through
  `PianoController.perform`, so they sound and light up like the player's notes.
  `PlayAlongController.advance` returns the notes to play each frame, and every way out
  of listening (stop, close, opening another song) goes through `PianoController`, so
  that what sounds is let go (the no-stuck-notes rule).
- Hands: a step waits on all its notes; with "either hand", on all of one hand's; with
  one hand, only on that hand's, skipping the steps it doesn't play
  (`PlayAlongStepEntity.right`/`left`: the top staff of a part is the right hand, the
  others the left; a one-staff part is either hand's). The choice is in
  `PlayAlongViewStore`.
- Loop: `loopStart`/`loopEnd` in `PlayAlongStoreReadyState` are when its first and last
  notes start, set at the note at the cursor. Playing goes back at the next note after
  the last (`until`): the waiting stops there (`PlayAlongRepository.start`'s `until`),
  listening loops too. A tap outside the loop moves the cursor there: from before it,
  playing goes on to the loop's end; from after it, to the song's; then back to its
  start. The sheet marks the
  two notes (`ScoreMarkerEntity`, in the sheet scheme's `onSurface` and `error`).
- The other hand: with one hand practised and `otherHand` on (`PlayAlongViewStore`),
  `advance` plays the other hand's notes as the cursor passes them, as listening does
  (`PlayAlongNoteEntity.right`/`left`).
- Restart on mistakes (`PlayAlongViewStore.restartOnMistakes`): a note that isn't the
  step's (nor of the step just played: a late or repeated note of that moment)
  still sounds and is held as wrong (red on the keyboard); letting go of the last one
  goes back to the loop's start, or the bar's without a loop. The piano feeds
  the play-along only the player's notes and releases (`perform`); what the song plays
  itself only sounds (`_performAll`).
- Sound presets (`ui/sound_presets`): built in (`SoundPresetRepositoryImpl.builtIn`) and
  saved by name with `shared_preferences`; `PianoController.applyPreset` sets every
  control. Reverb and resonance reach 200% (`PianoControl.max`): past 100% the reverb
  is all wet in a larger room, the resonance goes on to the filter's limit; a knob's
  whole turn covers a control's whole range.
- Export: a `SheetSelectionEntity` (a span of the song and its parts; today the loop,
  or the whole song without one) goes out through `SelectionExportRepository`, one
  `SelectionFormat` strategy per `SelectionExport` (`external/dto/models/
  selection_formats/`), to the clipboard. A new way out is a new `SelectionFormat` and
  enum value; other ways to select build the same entity. `TextSelectionFormat` writes
  English text bar by bar and hand by hand, to paste into a chat.
- Fingering is asked of a chat assistant in a compact format that saves tokens
  (`FingeringRequestModel`): the selection a beat per line, `bar.beat: notes` under
  each hand asked for, lengths only where a beat isn't split evenly (within 0.01
  beats: scores store rounded positions). In normal mode
  the answer holds only fingers in the request's order; safe mode (hard passages)
  writes each note with its finger. `FingeringRepository.request` copies it and keeps
  it, so `paste` checks the answer against it (`FingeringAnswerModel`: one answer per
  line, an item per note or chord, a finger per chord note, 1 to 5, the notes in safe
  mode). The lines that pass are kept per song file with `shared_preferences`, a
  later paste replacing only the notes it names; the failing ones can be asked again
  once, in safe mode (`retry`), also after a safe request, then are an error. A line
  answered twice fails. Fingers go on the score's notes
  (`ScoreNoteEntity.fingering`, `FingeringScoreModel`), so the sheet draws them, the
  text export lists them, and the steps carry them (`PlayAlongStepEntity.fingers`)
  for the keyboard to write on the keys to play next. `PlayAlongViewStore.fingering`
  shows or hides them (`ScoreViewOptionsEntity.fingering`); asking, pasting and
  clearing (asked first) sit beside it in the bar.
- MIDI shortcuts (`ui/midi_shortcuts`): a key of the MIDI keyboard can be given an
  action (`MidiShortcut`, today start over), learnt from the next key pressed and kept
  with `shared_preferences`. `PianoController` asks `MidiShortcutsController.handle`
  before sounding a MIDI event (a map lookup, on the hot path): a shortcut's key fires
  its action and never sounds; the mouse and computer keyboard still play it.
- Speed (in `PlayAlongViewStore`) paces both listening and the cursor. A metronome
  following the song (`MetronomeController.follow`) stops its own clock: the piano
  controller sounds the steps the cursor passes (`clickBetween`), so the clicks land on
  the song's beats, follow its speed and stop while it waits.
- The metronome and the sound controls are panels under the top bar
  (`PianoViewStore`), shut by default; the metronome's button shows a dot while it runs.
- Recent songs: `SongRepositoryImpl.load` remembers each song that opens (latest
  first, at most 10, a missing file forgotten), kept with `shared_preferences`
  (`RecentSongsDatasource`). The file dialog opens in the latest song's folder. The list is
  in a side drawer (`PlayAlongRecentStore`), opened from the top bar.
- Where practice was left (`SongPlaceRepository`): per song file, the step waited on,
  the loop, the parts, the hands, the speed, the note names, the zoom, one line or
  many and the hidden hands, kept with `shared_preferences` (all but the first three
  sit in `PlayAlongViewStore`, set from
  the place when a song opens). Opening a song goes on from there, and the play-along
  opens the latest recent song when it starts. It is kept from
  `PlayAlongController.advance` (a frame, never the notes' path) when practice moves
  to another bar or anything else kept changes, and exactly by `keepPlace` before the
  song closes, another opens or the app quits.
- Song files: one `SongFormat` strategy per file type
  (`external/dto/models/song_formats/`), given to `SongRepositoryImpl` in order; the
  first that takes the extension reads the file. A new type is a new `SongFormat` in
  `AppDependencies`, nothing else.
- `MusicXmlSongFormat` fits MusicXML to what `sheet_music` draws (see
  `MusicXmlSongModel`): one line per staff, with the voices merged and tied
  (`MergedStaffBar`); bars of the most common length, a pickup right-aligned, a cadenza
  run over several bars; the first key and tempo; accidentals worked out again against
  that key; tuplets drawn as plain values; repeats played straight through. Checked
  against the 69 scores of github.com/musetrainer/library.

### Routing and dependency injection

- Typed routes over `go_router` (`custom_go_router` package): `XRouteConfig` and
  `XRoute`, registered in `ui/app/app_routes.dart`. Every screen opens from its URL
  alone; inputs are primitives in path and query params.
- `get_it`: datasources and repositories are registered in `AppDependencies._init` as
  `registerFactory<Interface>(() => Impl(i.get(), ...))`. The audio engine and the MIDI
  reader are process-wide, so register them as lazy singletons and say why in a
  one-line comment, as music_transcriber does for its server process.
- Only routes use the service locator. Locator-resolved dependencies are positional
  and typed by interface; everything the caller builds (stores, child controllers) is
  `required` named.
- Configuration is compile time only (`Environment`, `--dart-define-from-file=.env`);
  keys go in `.env` and `example.env`.

### Workspace packages

Copied from music_transcriber; copy any other one from there too rather than writing a
new one:

| Package | Holds |
| --- | --- |
| `error_handler_with_result` | `Result<T>`, `Failure` hierarchy |
| `custom_go_router` | typed routes |
| `app_l10n` | strings (`intl_en.arb`, `intl_pt.arb`), `context.l10n` |
| `app_assets` | bundled assets (none today: the SoundFont is chosen at run time) |
| `app_design_system` | design-system widgets (not copied yet) |

Shared with the other music apps from `../music_lib` (its own repository and
CLAUDE.md), as a path dependency:

| Package | Holds |
| --- | --- |
| `sheet_music` | the score model, its engraving and `ScoreView` |

- Change `sheet_music` in `../music_lib`, following its CLAUDE.md. After changing its
  API, run `flutter analyze` and the tests in music_lib, here and in music_transcriber.

- A package never imports the app or another package's `lib/src`. Each has its own
  `pubspec.yaml` (`resolution: workspace`), `README.md`, `CHANGELOG.md` and barrel file.
- **Strings:** add each key to both `.arb` files. Name it after its English text in
  snake_case ("Could not load the instrument" → `could_not_load_the_instrument`). Use
  `x`, `y`, `z`, `w` for placeholders. Never prefix keys. The agent may move
  hard-coded UI strings in its own diff into both files without asking.
- Don't extract new packages unasked; suggest it when it clearly fits.

### Tests

- Mirror `lib/` under `test/src/`. Name tests `given ... when ... then ...`. Shared
  fakes live in `test/src/fakes/`.
- The sustain rules, the MIDI parsers (aseqdump lines, WinMM short messages), the
  metronome step, the note recorder, the play-along rules, the score-to-steps model,
  the song formats, the selection formats and the fingering lines are pure logic:
  keep them fully unit-tested through every move.
- Widget tests inject fake repositories and stores. No real MIDI device or audio
  output.

## Code style

- Follow `analysis_options.yaml`: music_transcriber's lints (relative imports, single
  quotes, trailing commas, `prefer_final_locals`, `unawaited_futures`, no `print`).
- **No `///` doc comments or explanatory comments**, except for something truly
  non-obvious (an ALSA quirk, a measured latency, a workaround), as `//` comments.
- Small single-purpose classes; split rather than grow. Prefer `const` constructors and
  immutable state.

## Coupling and duplication

- **Duplicate rather than tie together.** Extract only with a real purpose: a
  meaningful named operation, hidden complexity, or a true single point of change.
- No features reaching into each other's controllers, stores or components.
- **Share what must have one source of truth** (domain contracts, `Result`/`Failure`,
  routing, design system) through a domain contract or a package.

## Open follow-ups

The refactor to this architecture is done. Left for the user to decide:
- `app_design_system`, with `PianoKeyboardWidget` as its first widget.
- Releasing notes and stopping `aseqdump` on exit relies on
  `AppLifecycleListener.onExitRequested`: a killed process can still leave an
  `aseqdump` running.
- MusicXML loses some notation to `sheet_music`'s model: one voice per staff, one bar
  length, one key and no tuplets. Letting the model have voices and per-bar time and key
  signatures would remove the workarounds in `MusicXmlSongModel`, but it changes the
  package music_transcriber shares.
- `SongEntity` (domain) holds `sheet_music`'s `ScoreEntity`, so the domain depends on a
  Flutter package, as music_transcriber's does.

## Don't touch without asking

- Bundling a SoundFont again. At about 140 MB FluidR3 is git-ignored (`*.sf2`); ask
  before committing one (it would need Git LFS).
- `install.sh`'s install paths and app id. It writes to `~/.local`.
- The version in `pubspec.yaml`.

## Git

- Commit only when the current request asks for it. Commit messages say what changed
  (today's history is all `.`).

## Sibling projects

This is one of several music apps the user is building: `music_transcriber`
(recording → sheet music, with a SoundFont player), `violin_app` (microphone → pitch
and spectrum) and this piano. They keep validating the same pieces:
- a SoundFont player (`dart_melty_soundfont` + FluidR3);
- MIDI notes and note naming (letters and do re mi);
- real-time audio output on Linux;
- the same architecture and workspace packages.

When one of these pieces is changed here, keep it easy to lift into a shared package
later: no app imports inside it, and a constructor-injected interface. Don't create the
shared package unasked; point out when one would fit.
