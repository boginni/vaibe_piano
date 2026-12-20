# CLAUDE.md

Rules for changing code in this repository. The app follows the architecture of
`music_transcriber` (`~/StudioProjects/music_transcriber`), which is the reference for
the rules below. **Where the code and these rules disagree, the rules win. Don't fix
that gap on the side of another task:** point it out and let the user decide (see
"Open follow-ups").

## Project

Vaibe Piano is a desktop virtual piano.
- **Input:** a MIDI keyboard, the computer keyboard (A–; as one octave from middle C,
  space as the sustain pedal), the mouse, or the microphone (one note at a time,
  found by music_lib's `pitch_detection`, as violin_app does; captured with the
  `record` plugin, through `parecord` on Linux).
- **Sound:** a SoundFont (`.sf2`, e.g. FluidR3) the player chooses from the sound
  menu and that is kept between runs (`SoundFontFileDatasource`, `shared_preferences`,
  with the last 10 used offered again under "Recent SoundFonts", each copied to
  the app's data folder when chosen, so the original can go). One SoundFont
  at a time, beside the synth piano, which is always there: Settings → Sound
  ticks one, and unticking it leaves the synth piano alone
  (`SoundController.closeSoundFont`) and none opened at the next start. A new
  one, picked or opened with the app, is shown first, apart from the one in
  use (`SoundFontPreviewRepository`, `SoundFontPreviewController`, a dialog put
  up by `ShellPage`): its sounds by family, each heard while held on
  `SynthChannelEntity.preview`, and "Add and use" (`ShellSoundFontController`),
  recorded key by key by music_lib's `music_synth` (`SoundFontKeySampler`, the synth
  piano `SimpleKeySampler`) and played live through `flutter_soloud`. A General
  MIDI SoundFont's presets are grouped by family; one whose names don't match
  their numbers (`SoundFontPresetsModel.isGeneralMidi`: a quarter of bank 0's
  must), as an organ's, by bank in its own order, and no song part is matched
  to its presets by number (`SoundRepository.chooseSoundsByPart`). Until one
  is chosen, or when it can't be read, only the built-in synth piano plays.
- **Also:** a choice of audio output for everything, or for each of your
  sound, the playback and the metronome (kept between runs, in the settings
  Sound section, `AudioOutputsEntity`, `AudioOutputChoiceDatasource`), a metronome, recording of held notes, and a
  play-along: a score waits on each note or chord until it is played. Scores come from
  MusicXML (`.mxl`, `.musicxml`, `.xml`), MIDI files (`.mid`, `.midi`) or
  music_transcriber's `sheet.json`.
- **Platform:** Linux, Windows and macOS desktop, and the web (`flutter build web`:
  the synth piano, the computer keyboard, the mouse, levels and picked songs, MIDI by
  the browser's Web MIDI, `WebMidiDatasource`; no SoundFont, side outputs, exports
  or local folders there). MIDI comes, behind `MidiDatasource`
  (`forThisPlatform`, picked by a conditional import), from the ALSA sequencer
  through `libasound` and FFI on Linux (`AlsaSequencerDatasource`, its
  functions in `AlsaSequencerBindingsModel`, loaded when MIDI is first used;
  each reading in an isolate of its own waiting on `poll`,
  `AlsaSequencerReader`, its events turned into WinMM's short messages,
  channel and all, `AlsaSequencerEventModel`; no command-line tool, no text
  parsed; devices found again when the sequencer's announce port, 0:1, says
  one came or went, `MidiDatasource.deviceChanges`, never polled: a fork of
  the app every few seconds was heard as a glitch on a held note; polled
  every 2 s where there is no such port), from WinMM through FFI (`win32`) on Windows, and from
  the runner on macOS, iOS and Android (`RunnerMidiDatasource`: CoreMIDI in
  `macos/Runner/CoreMidiInput.swift` and its copy in `ios/Runner`, Android's MIDI
  API in `AndroidMidiInput.kt`, each as WinMM short messages over the
  `vaibe_piano/midi` channels: CoreMIDI's callback can't go through FFI).
  No plugin is needed. The Windows build can only be made on Windows
  (`flutter build windows`), the macOS and iOS ones on a Mac; `install.sh` is Linux only,
  `install_macos.sh` installs into `~/Applications` or makes a `.dmg`. The macOS app
  isn't sandboxed, so recent songs reopen by path.
- **Phones and tablets** (Android, iOS), held sideways only, full screen: the
  same app, with the system's file dialog (`FileSelectorFilePicker`), the
  exports in the app's documents (the Files app shows them on iOS) and no
  folders to open. On a touch screen narrower than 1100 px the piano shows 15
  white keys (`PianoStore.spanAt`, `PianoSpanEntity`), the falling notes'
  lanes and the effects on the same keys, with all 88 small under them
  (`PianoSpanStripWidget`: a touch shows the keys around it, the arrows move
  an octave); the keys follow the step at the cursor
  (`PianoController.followNotes`, from `ShellSongController.advance`), moving
  only when its notes are out of sight. Narrower than 900 px the side panels
  open over the song, a tap beside them closing them (`ShellFrameComponent`),
  the playback panel starting shut on a touch screen; the settings fill a
  screen smaller than 900×600.
- **Open with:** a score opened with the app from a file manager (`.mxl`,
  `.musicxml`, `.xml`, `.mid`, `.midi`) opens in it (`OpenWithRepository`,
  `ShellOpenWithController`); a SoundFont (`.sf2`, `OpenedFileKindEnum`) is
  shown, to be added, and the song stays. Started that way, the app always starts quickly
  (`SplashController`) and opens that file in place of the song left open; while
  it runs, no second copy starts: the file goes to it, and opens as a recent song
  does, letting go of the one open. All of it is `feature_support_lib`'s
  `feature_open_with` (its README): the runners' side is its plugin
  (`OpenWithReceiver`; the runners only call
  `feature_open_with_handle_command_line` on Linux, single instance in release
  builds, and `FeatureOpenWithSendToRunningApp` on Windows). The file types and
  their icons are pubspec.yaml's `feature_open_with:` section, turned by
  `dart run feature_open_with:generate` into `app_assets`'
  `assets/open_with/` (`AppAssetsOpenWith.folder`: the registration scripts,
  the MIME package, a folder of icons per type, all listed in its pubspec by
  the generator) and
  macOS's `Info.plist` document types, `FileIcons` and Xcode resources; the
  icons are drawn by `tool/make_file_icons.py` into `packaging/file_icons`.
  `install.sh` and `install.ps1` run the bundled `open_with_linux.sh` and
  `open_with_windows.ps1`; a release build runs them itself at start
  (`OpenWithRepository.registerWithSystem`, `ScriptOpenWithRegistration`,
  nothing while its stamp matches), so an app unzipped from a release is
  offered too. The app is made a type's default only where the user picked no
  other program.

Domain vocabulary is **English**, with music and MIDI terms (`note`, `velocity`, `sustain`,
`pitch bend`, `control change`, `sound`, `input`, `metronome`, `step`). There is no
"instrument" that bundles things: the **input** (where notes come from: MIDI, the
computer keyboard, the mouse; the microphone to come, several at once), the **sound**
(what is heard: a SoundFont preset or the synth piano, `SoundEntity`), the
**instrument view** (what is drawn: the piano keyboard; a fingerboard to come) and the
**song view** (the score; tiles to come) are independent choices. Don't tie one to
another (a violin is not "mic + fingerboard + violin sound").

With a song, "play" alone is ambiguous; use these terms in the UI, the code's
comments and prompts:
- **Playback**: the app plays the song by itself and you listen (the "Playback"
  button; `listening`, `toggleListening` in the code).
- **Practice**: you play; the song waits for your notes, or, live, runs in
  tempo and tells which came in time (`PracticeModeEnum`).
- **Accompaniment**: what the app plays *while* you practise: the instruments you
  don't play and, with one hand practised, the other hand
  (`PlayAlongViewStoreState.accompaniment`).
- **Your parts**: the song's instruments you play (`PlayAlongStoreSuccessState.parts`).

## Commands

```bash
flutter pub get                 # also generates app_l10n's git-ignored *.g.dart
flutter analyze                 # clean today
dart analyze                    # the same, plus our own linters (../feature_support_lib)
flutter test                    # 531 tests, all passing today
flutter run -d linux
flutter build web               # or flutter run -d chrome
flutter build apk               # Android; iOS: flutter build ios, on a Mac
cd packages/app_l10n && flutter gen-l10n   # after changing the .arb files
dart run feature_open_with:generate        # after changing pubspec's feature_open_with: or an icon
./install.sh                    # build and install into ~/.local (app menu entry)
./install.sh --uninstall
flutter run -d macos
./install_macos.sh              # build and install into ~/Applications
./install_macos.sh --dmg        # build/Vaibe Piano.dmg, to install on another Mac
./install_macos.sh --uninstall
flutter build web && firebase deploy --only hosting --project vaibe-piano
                                # the web app, at vaibe-piano-online.web.app
```

Releases: `.github/workflows/build.yml`, started by hand (Actions > Build > Run
workflow), builds Linux, Windows, macOS and Android; run on a `v` tag, it
publishes them as a GitHub release, which the landing page's `releases.json`
links to. It checks out `music_lib`, `feature_lib` and `feature_support_lib` at
their default branches, so push those first. The Android APK is signed with the
`ANDROID_KEYSTORE_*` secrets, or a key made for the run without them.

Verify every change with `dart analyze` (`flutter analyze` doesn't run our
linters) and the tests; say when a change isn't
exercised by tests.

## Real-time audio comes first

A piano is judged by latency and by notes that never get stuck. These rules outrank the
architecture rules where they conflict:
- **Nothing waits between an event and the sound:** a key press or MIDI event to
  `noteOn`. Don't put an `await`, logging, allocation-heavy work or
  `notifyListeners` storms there. The synth's methods return `Future<Result>` like
  every repository's, but their work runs as they are called (an `async` body runs
  up to its first `await`, and theirs have none); the caller starts them without
  waiting and only their failure is awaited (`SoundController._throwIfFailed`). A
  MIDI keyboard's or the microphone's notes come through a synchronous broadcast
  stream (`MidiConnectionStore.events`), so a key reaches the sound in the same
  call.
- **No stuck notes:** losing a device, switching a sound or an output, or closing
  the app releases every held and sustained note, the pedal and the pitch bend
  (`SynthRepository.releaseAll`, called from `SoundController.releaseAll` and
  `AppController.close`).
- **Slow work happens off the hot path:** listing audio outputs can stall playback, so
  it runs on demand, never on a timer.
- **Measure before keeping.** A change to the synth, the voices or the event path is
  checked by playing it (a fast trill, a held chord with the pedal, a sound switch
  mid-chord), not just by tests.

## Target architecture

Same layers and patterns as `music_transcriber`. Read its `CLAUDE.md` and, for each
pattern, the hand-written code it names as the reference (`ui/projects`, `ui/history`,
`domain`, `external`, `packages/`).

```
lib/main.dart                      bootstrap only
lib/src/domain/                    entities, params, repository interfaces, failures. Pure Dart.
lib/src/external/                  datasources (the ALSA sequencer, WinMM, SoLoud, SoundFont), repository impls,
                                   stores/ (what they keep in memory), audio/ (what turns notes and sound into each other)
lib/src/ui/                        app/ (composition root, routes), one folder per feature
packages/                          workspace packages, each exportable as is
test/src/                          mirrors lib/src/
```

### Layer rules (non-negotiable)

- `ui` imports only `domain` and workspace packages, never `external/`. Sole exception:
  `ui/app/app_dependencies.dart` (composition root).
- `domain` never imports `external/`, `ui/` or Flutter.
- Entities sit in `domain/dto/entities/<feature>/`, named after the UI feature
  they belong to (`play_along/song_entity.dart`, `settings/settings_entity.dart`);
  one used across features with no home of its own (`midi_event.dart`,
  `note_name.dart`) stays at the root of `entities/`. Their tests mirror it.
- `external` implements domain contracts and is the only layer touching SDKs and I/O:
  the ALSA sequencer (`libasound`), WinMM (`win32`), `flutter_soloud`, `music_synth`'s samplers, files.
  Static or singleton SDK calls (`SoLoud.instance`) go behind a class.
- `dart:io` is imported by `feature_support_lib`'s `platform_io` alone
  (`avoid_dart_io`): datasources receive its `FileSystemDatasource`,
  `ProcessDatasource`, `HostPlatformDatasource` and `BackgroundWorkDatasource`,
  which work on the web too. What can't be built for every platform (WinMM's FFI,
  Web MIDI, `side_outputs`' FFI) is picked by a conditional import. Platform
  specifics (ALSA, PipeWire, WinMM) live only in `external/` datasources. Paths
  may use `/` or `\`.
- Constructor parameters are interface types, never `*Impl`.

### Repository chain

```
domain/repositories/x_repository.dart          abstract interface class XRepository
external/datasources/x_datasource.dart         class XDatasource { ... }   // throws
external/repositories/x_repository_impl.dart   catches, returns Result<T>
domain/factories/x_factory.dart                abstract interface class XFactory
external/factories/x_factory_impl.dart         pure, synchronous, no I/O
```
- **Every repository method returns a `Future<Result<T>>` or a `Stream`**
  (`repository_methods_return_future`), whatever it does today: its caller can't
  tell whether it reads memory, a file or a server, and doesn't need to.
- **A repository takes no function** (`repository_takes_no_functions`): what it
  would call back comes out of a `Stream` it returns.
- **A factory turns data into other data** (`SheetWritingFactory`,
  `PlayAlongNotesFactory`, `PrimaryPitchFactory`): injected like a repository, its
  methods synchronous, given no datasource, repository or store
  (`factory_without_io`). What keeps state between calls is a repository.
- **Repositories own business logic and composition.** There is no use-case layer.
  The sustain-pedal rules in `SynthChannelPlayer` (`external/audio`) are the core
  business logic: keep them in one place, pure and unit-tested.
- **Nothing mutable, static or private hides in them** (`architecture_lints` warns):
  - What a repository or datasource keeps in memory (a subscription, a timer, a
    cache) is in a plain class it is given, under `external/stores/`
    (`LoadedSoundsStore`). Only the UI's stores extend `ChangeNotifier`. Two
    classes sharing a store are given the same one by `AppDependencies`.
  - Such a store only holds (`data_store_holds_state`): no constructor
    parameters, no setters, and no method that is async or changes it. It may
    keep a pending `Future` or a `Completer`, and answer questions about what it
    holds (`MidiConnectionStore.status`, `LoadedSoundsStore.isInUse`); the
    repository or datasource given it does the changing.
  - Fixed values come through the constructor, or live in the entity or enum they
    describe. The names things are saved under are in `PreferenceKeyEnum`: changing
    one loses what players saved.
  - A repository has no private methods. One used once is written where it is used;
    any other goes to the datasource, model or entity it belongs to
    (`KeySampleModel`, `RecentSongModel.listFromJson`).
  - A default the player can meet (the first sound, its channel) comes from a
    datasource (`SoundDefaultsDatasource.getDefaultSoundSettings`).
- **Datasources are the backend:** all I/O happens there and nowhere else.
- **Failures:** repository methods return `Future<Result<T>>` from
  `error_handler_with_result`. New failures
  extend `Failure` and set `isFatal`. Error text shown to the user comes from l10n,
  never from `'Could not …: $e'` strings built in a controller.
- **Streams** (MIDI events, device lists, the account, files sent to the app, the
  metronome's beats): the repository returns a `Stream<Result<T>>`, failures coming
  as values (`toResultStream`), or a plain `Stream<T>` for the notes themselves.
  A `StreamController` it needs is in its store (`MidiConnectionStore.statuses`),
  given like any store; what to start while it is listened to and stop once
  nothing listens is its `onListen` and `onCancel`. The controller that listens
  keeps the subscription in its own store (`MidiInputStore.statuses`,
  `AccountStore.subscription`) and cancels it; there is no `stopWatching`. A
  stream whose listener may start the same work again (the metronome's beats) is
  asynchronous: a synchronous broadcast can't fire while firing.

### UI feature

Layout per feature: `ui/<feature>/<feature>_route.dart`, `controllers/`, `pages/`,
`components/`.
- `XStore extends ChangeNotifier implements ValueListenable<XStoreState>`, with a
  **sealed** `XStoreState` and a factory constructor per state (`SoundStore`,
  `PlayAlongStore`).
- **A state is a screen, not a variant** (the Cubit pattern, without the package).
  Each state is one distinct thing the page shows, paired with its own component:
  `initial`, `loading`, `empty`, `success` or `failure`, and no other
  (`store_state_names` warns). `SoundStore`: `initial` (nothing),
  `loading` (`SoundLoadingComponent`), `failure` (`SoundFailureComponent`), `success`
  (the sound menu and controls). Data lives only in the state where it exists
  (`SoundStoreSuccessState.sounds`, `PlayAlongStoreSuccessState.song`), so nothing
  is `late` or nullable waiting for a load: "the song is null" can't happen. Never
  split one screen into several states that build the same component with small
  changes (a `running` and a `stopped` metronome, a `listening` song, a
  sound loading inside the sounds shown): that difference is data inside the
  state (`PlayAlongStoreSuccessState.listening`,
  `SoundStoreSuccessState.loadingSound`, a mode enum) or a nested store. Two
  states that build the same component are one state.
- **A store with a `StoreState` always starts in `initial`**, one immutable value
  with `copyWith` too (`HeldNotesStoreState.initial()`)
  (`XStoreState _state = XStoreState.initial();`), the page before the controller
  has acted: an empty form, a blank frame on a page that loads on open
  (`SoundStore`), no song open (`PlayAlongStore`, which closing a song goes back
  to). Only the controller moves it on (`init()` → `loading` → `success` / `empty` /
  `failure`).
- **Plain fields sit next to the states** (MobX-style observable fields with
  `notifyListeners`, without the package) for what exists whatever the state is: the
  open panel, a filter, form controllers (`SoundPresetsStore.name`). A value that
  only exists once loaded goes in its state instead. A store whose page section has a
  single screen has fields only, no sealed state, and the page listens with a
  `ListenableBuilder`: `MidiInputStore` (`status`, `failure`), `AudioOutputStore`
  (`listed`, `outputs`, `chosen`, `failure`), `MetronomeStore` (`settings`,
  `running`, `currentBeat`, `followingSong`), `ShellStore`, `SoundPresetsStore`,
  `PlayAlongRecentStore`, `PlayAlongCursorStore`. Fields that are read and kept
  together may be one immutable value with `copyWith` (`PlayAlongViewStore`,
  `MidiShortcutsStore`); that is still fields, not a state. Don't invent `initial` /
  `success` just to have a pair; add the sealed state when a second screen appears.
- **Constructors run no logic**, in any class (stores, controllers, routes,
  repositories, datasources, widgets, entities): they only assign fields and create
  the objects the class owns in field initializers (`SoundPresetsStore.name`,
  `ShellRoute`'s `late final` stores). No loading, I/O, subscriptions, listeners,
  `init()` calls, computation or branching; that starts in an explicit method
  (`controller.init()`, called by the page after the first frame). A value derived
  from the fields is a getter, or a `late final` field when it is read on the hot
  path (`MidiShortcutsStoreState.byNote`). Picking an implementation is a static
  method, not a factory (`MidiDatasource.forThisPlatform`).
- **The store holds all state** that affects what the player sees or submits: pressed
  notes, pedal, controls, the selected sound and output, errors, text typed (a
  preset's name), and any controller (`TextEditingController`, `ScrollController`,
  `AnimationController`, `FocusNode`…) needed to restore the widget as the player left
  it. The deciding question is the effect, not the type. The store creates and
  disposes those controllers (`SoundPresetsStore.name`); reading and checking what was
  typed is the controller's. Pages and components keep no variables of their own.
- **A small widget may keep a controller that only animates what the store already
  says**, never the state itself: `PlayAlongClockComponent`'s `Ticker` moves the cursor
  held in `PlayAlongCursorStore`. Which key each pointer is on while it is down
  is state too: it is in `PianoStore` / `ViolinStore`, the notes pressed in
  `HeldNotesStore`.
- **Per-item state goes in nested stores.** A store (or its ready state) holds a list
  of item stores, each with its own `isExpanded` (say, a `RecentSongItemStore` per song
  in `PlayAlongRecentStore`), and its controller too when that matters.
- When unsure, ask.
- **Controllers are `const`, stateless plain classes:** only `final` injected
  dependencies. No mutable fields, timers or subscriptions. Timers (device scan,
  metronome) are started by a repository or datasource and kept in its store.
- On failure: `store.state = XStoreState.failure(result.failure); result.failure.throwError();`,
  or, in a store of fields, `store.failure = result.failure;` before throwing.
  Never swallow errors.
- `XPage` is a `StatefulWidget` that calls `controller.init()` in a post-frame callback,
  then switches exhaustively over the state (`ValueListenableBuilder` /
  `ListenableBuilder`): one component per state, one state per component.
  Its `State` holds no state of the page's: only what ties it to the framework (the
  `AppLifecycleListener` that keeps the place before quitting).
- **A page file holds the page and its `State`, nothing else.** Every section is a
  component in its own file under `components/`, one class per file, no private
  widget classes in the page. A component takes data, the stores it shows (it
  may listen to them itself, as `ShellStatusBarComponent` does) and callbacks,
  never a controller; the page only wires controllers to components. Where a
  section holds a piece that depends on more than its data (a channel's sound
  menu), it takes a widget or a builder for it (`SoundInstrumentCardsComponent.soundMenu`).
- **Only `build` returns widgets.** When wiring a section to its controllers is too
  much for the page, or is needed twice, it is a page of its own: a
  `StatelessWidget` in `pages/` that takes the controller and has no `init`
  (`SoundChannelControlsPage`, one per settings tab in `ui/shell/pages/settings/`).
- Keyboard handling maps keys to controller calls; the key-to-note map is data, not
  widget logic.
- Naming: `XComponent` is a section owned by one page; `XWidget` is a small reusable
  piece (`PianoKeyboardWidget` is a design-system candidate).
- The **shell** (`ui/shell`) is the app's one screen and its main state, as
  music_transcriber's is. `ShellRoute` builds every store and controller (the
  composition root after `AppDependencies`). `ShellStore` holds the layout
  (`ShellStore.view`, `ScreenViewEntity`) and which panels are open.
  `ShellController` ties the features together (below) and holds what applies
  whatever is played (the output, `ShellController.selectOutput`, which lets
  every note go first; the note naming, below). `ShellPage` draws the song bar, the song and instrument
  views, the status bar, the side panels and the settings dialog
  (`ui/settings`'s components). `HeldNotesStore` and `NoteTrailStore` are the
  shell's, written on the notes' path. A login route goes beside `ShellRoute` in
  `AppRoutes`, not inside it; what is the user's (the account, signing out) goes
  in the shell.
- **Account** (`ui/account`, the start of the online features): `feature_lib`'s
  `feature_auth`, today over its `sandbox_auth_adapter` (an offline server
  inside the app; the page that waits for an email shows it itself, as none
  is sent, `AppAuthSettings.withEmail`, `AppSandboxMessageComponent`; never
  for production). The app always has an account
  and starts as a guest: the session is kept in memory, the accounts made
  in `shared_preferences` (`AppDependencies._sandboxAuth`).
  `AccountRepository` (`start`: the one signed in, else a new guest;
  `watch`; `signOut`: back to a new guest) over the `AuthAdapter`,
  `AccountStore` (`initial`, `loading`, `failure`, `success`) and
  `AccountController`, started by `ShellController.init` without holding
  it up. It is the settings' Account section, where an inbox and the online
  settings will go: a guest can sign
  in or create an account (keeping the guest's data, `isUpgradingGuest`),
  one signed in can sign out. The auth pages (`ui/auth`, copied from
  `feature_lib`'s app) are routes pushed over the shell, never in its
  place (`AppAuthNavigator.openHome` pops back to it), so the sound, the
  song and the devices stay as they were.
- **Planned features** (progress online, friends, the score library, song
  writing, the song generator) are designed in `docs/online_features.md`: read
  it before building one, and change it when the design changes. Only their
  contracts exist (`PracticeHistoryRepository`, `ProgressSyncRepository`,
  `FriendsRepository`, `ScoreLibraryRepository`, `WrittenSongRepository`,
  `SongGeneratorRepository`), with no implementation yet. All work on this
  computer first, never on the notes' path; a server error is an
  `OnlineFailure` with a reason.
- **Settings** (`ui/settings`): what applies whatever is played and is kept
  between runs is one `SettingsEntity`, saved whole with `shared_preferences`
  by `SettingsRepository`. `SettingsStore` has a sealed state (`initial`,
  `loading`, `failure`, `success` holding the `SettingsEntity`), and
  `SettingsController` loads it (`init`) and, for each change, saves the new
  settings and emits them as a new `success` state. A new setting is a field
  of `SettingsEntity` and a setter on `SettingsController`; what other features
  must follow (the sheet's naming) is passed on by `ShellController`. The
  theme (system, light, dark) and the language (system, English,
  Português) are settings too, applied by `AppWidget` above every route,
  so `SettingsStore` is registered in `AppDependencies` (a
  lazy singleton) and `ShellRoute` takes it from there. The only other stores
  there are `SoundStore` and `SoundPresetsStore`, which the splash fills. The
  dialog (`SettingsDialogComponent`) has a list of sections down its left side
  (`SettingsNavigationComponent`, `SettingsTabEnum`) and the one picked beside it, at
  one size for all; what each shows is a page of its
  own (`SettingsInputPage`, in `ui/shell/pages/settings/`), picked by `ShellSettingsPage`. The computer's
  keys play on while it is open. Leaving a section stops what was tried or waited
  for in it (`ShellController.leaveSettingsTab`). The sections:
  **Account**; **General** (theme, language, note naming, effects, and the three
  below); **Metronome** (a bar of each sound and rhythm can be heard before it is
  picked, `MetronomeController.previewSound`, `previewRhythm`,
  `MetronomeStore.previewing`, on the metronome's one clock, which goes on after
  if it was running); **Hot keys**; **Instruments** (the player's sound); **Input**;
  **Sound** (the SoundFont files, the recommended ones, the outputs, the
  reverb); **Local files**;
  **About** (`ui/about`: the version, by `package_info_plus`, and the licences).
  "One panel at a time" (`SettingsEntity.onePanel`): opening the view, the sheet
  or the metronome panel shuts the others. "Quick start" (`fastStart`): the splash
  doesn't read the SoundFont, so only the synth piano is there until one is picked;
  the player's sound is remembered meanwhile (`SoundStore.soundToRestore`).
  Every start is on the built-in sound (`SoundController.init`); the SoundFont is
  opened after it as one picked from the menu is (`openLastUsedSoundFont`). "Keep
  running in the background" (`keepOpen`, desktops only): an icon in the menu
  bar or the system tray (`TrayRepository`, `ShellTrayController`, through
  `tray_manager` and `window_manager` on nativeapi, `NativeTrayDatasource`,
  none on the web or phones) opens the window again or quits; closing the
  window only hides it, everything playing on (`AppController.hideInsteadOfQuitting`).
  On macOS a click on the icon opens its menu, Cmd+Q still quits and the Dock
  icon brings the window back; elsewhere a click opens the window and the menu
  is on the right button. On Linux the build needs `libx11-dev` and `libxi-dev`.
- **Recommended SoundFonts** (`ui/recommended_sound_fonts`,
  `RecommendedSoundFontsRepository`): where to get SoundFonts, a tile each
  (the website's icon, a title, a description in the player's language)
  that opens the website in the browser (`BrowserRepository`,
  `url_launcher`). The list is `app_assets`'s
  `assets/recommendations/soundfonts.json`, read from the repository on
  GitHub, so editing it there reaches players without a release; offline,
  the section only says so (`RecommendedSoundFontsFailure.isOffline`). A
  debug build reads the app's own copy instead, so an edit is seen before
  it is pushed (`RecommendedSoundFontsDatasource.readsLocalCopy`). Asked for when
  the Sound section is first shown (`ShellController.showSettingsTab`).
- **Local files** (`ui/local_files`, `LocalFilesRepository`): the settings' section
  that opens the app's folders (`LocalFolderEnum`: what is saved, the SoundFonts,
  the exports; downloaded songs will have theirs). On Linux, `path_provider`
  falls back to `~/.local/share/vaibe_piano`, which is where `install.sh` puts the
  program after deleting it, and everything saved with it; so the splash first
  makes `~/.local/share/dev.bfranca.vaibe_piano` and copies what was saved there
  (`LocalFilesDatasource.prepare`), before anything saved is read.
- **Splash** (`ui/splash`, the first route): greets by the time of day
  (`DayPartEnum`) while the settings, then the sound load (`SplashController`,
  1.2 s at least, no wait with a quick start), then goes to the shell, also when the sound fails, whose
  screen shows it.
- **Note naming is global**: letters (C D E) or do re mi, a setting
  (`SettingsEntity.naming`, `ShellController.setNaming`). It applies to every note
  shown: the keys, the violin's strings, the notes held, the tuner, the MIDI shortcut's key and the
  sheet's names (`PlayAlongViewController.setNaming`, set from the global one,
  never kept per song). A component that shows a note takes `noteNames`, the
  seven natural names, and names it with `NoteNameEntity.named`; never hard-code
  `NoteNameEntity.letter` in the UI. Text written for a chat assistant (the export,
  the fingering request) stays in letters.
- **"Practice" names only the practice term.** `ui/practice` is the practice
  panel and nothing else: `PracticePanelComponent`, its sections (how to
  practise, your parts, the attempts) and `PracticeController` (ticking a part, matching your sound to
  the instrument you play). Never name the screen, the layout or the
  coordinator "practice". The saved layout keeps its old preferences key
  (`'practice_view'`) so what players saved is still found.
- Both big controllers hand parts of their work to child controllers, one job
  each. `ShellController`: `ShellLayoutController` (the view and its panels),
  `ShellSongController` (opening, playing, counting in), `ShellFreePlayController`
  (the blank sheet), `ShellHotKeysController` and `ShellPerformanceController`
  (what sounds lights up). `PlayAlongController`: `PlayAlongRunController` (where
  it is, loops), `PlayAlongPlaybackController`, `PlayAlongScoringController`,
  `PlayAlongViewController`, `PlayAlongTraceController`, `PlayAlongSessionController`
  and `PlayAlongFingeringController`. Tests build them with
  `shellControllerFixture` and `playAlongControllerFixture`.
- Features: `shell` (the screen, its layout and the notes held), `settings`, `practice` (the practice panel), `sound` (the
  SoundFont or synth sound, its controls; `SoundController`), `input` (the computer
  keyboard map, the pedal and held-notes display), `instrument_view` (what is drawn
  under the song: `InstrumentViewComponent`, today `PianoKeyboardWidget`), `devices`
  (MIDI input and audio output), `metronome`, `play_along`, `midi_shortcuts`,
  `sound_presets`, `scoring`, `levels` and `splash`. `ShellController` orchestrates the others through child
  controllers, as music_transcriber's `ProjectsController` does with
  `server_status`: a note from any input (`ShellController.play`) sounds
  (`SoundController.perform`, nothing while no sound is ready), lights up
  (`HeldNotesStore`), then the play-along hears it. The microphone's notes don't
  sound (you hear your instrument) and go through the MIDI shortcuts like the
  keyboard's (`MicrophoneInputController`, `MicrophoneInputRepository`,
  music_lib's `PitchNoteTracker`: a note starts once two windows agree on it,
  and ends after about 90 ms of silence, holding through a pitch within a
  semitone, so a long note isn't heard as struck again and again). How the
  pitch is found and cleaned (`PitchSettingsEntity`: McLeod or the original
  autocorrelation, a clarity floor, a gate relative to the loudest lately,
  jumps taken once several readings agree, a running median; `pitch_detection`'s
  `PitchReadingFilter`; or several notes at once, `PitchSettingsEntity.maxNotes`,
  by `MultiPitchDetector` on twice the window and `MultiPitchNoteTracker`, each
  note started and let go on its own, the pitch handler given every pitch heard,
  strongest first) is set in the settings' Input section, by a preset
  (`PitchPresetEnum`: one note, violin, double stops, voice, guitar, piano chords;
  "Custom" when none has these values) or the fine tuning under them, and kept
  with `shared_preferences` (`PitchSettingsDatasource`). The input, the sound, the
  instrument view and the play-along never know about each other: a new input, sound,
  view or song view plugs in at `ShellController` and `ShellPage` alone, and
  input works without any sound.
- Screen layout (`ShellStore.view`, `ScreenViewEntity`, kept with
  `shared_preferences` by `ScreenViewRepository`): the song above the instrument,
  the song only, or the instrument only (`ScreenLayoutEnum`), arranged by
  `ShellLayoutComponent`; the song shown as the sheet, notes falling onto the
  instrument, or both (`SongViewEnum`); the instrument drawn as a piano keyboard
  along the bottom or a violin's or a viola's fingerboard down the left
  (`InstrumentViewEnum`, its `strings` a `BowedStringsEntity`: the open strings
  and the sizes, the viola's C G D A on a neck 16% larger every way, drawn at
  the violin's scale in a column as much wider; everything drawn for the
  violin takes one,
  `ViolinFingerboardWidget`, under `instrument_view/violin/` as the piano's
  are under `instrument_view/piano/`, each with its store (`PianoStore`,
  `ViolinStore`: the pointers down, the violin's zoom and width): first position, `ViolinPositionEntity`, the tapes 0, L1, 1,
  L2, 2, 3, L4, 4, H4, at a real violin's proportions, `ViolinLayout`: the board
  tapers to the nut, the tapes sit where the string is stopped, and the board
  below first position stays empty, drawn 30% larger than fitting the height,
  `ViolinLayout.zoom`, so its far end runs off the bottom; a gap,
  `ShellLayoutComponent.gap`, keeps it apart from the lanes of notes). Falling notes (`FallingNotesWidget`,
  `ui/song_view`) use the instrument's lanes (the keys through `PianoKeyLayout`, or,
  for the violin, a column beside the fingerboard with a lane per string, each
  note a thin line with its tape in a large badge, `markers`, on half the
  piano's time window so notes stand further apart). The badge is the
  theme's container color with its text color, ringed in the note's, so it
  reads whatever the note's color; the lanes show the finger or the note's
  name (`ScreenViewEntity.laneLabel`, `LaneLabelEnum`, "Falling notes show"
  in the view panel; on the piano, the name on the bar or nothing). In playback they are
  in their instrument's color; while you practise, your notes are in the hand's
  color (right `primary`, left `secondary`) and the others in their instrument's,
  faded;
  with no song, the notes played rise instead, whatever the song view (`NoteTrailStore`, written on the
  notes' path, its view asleep while nothing moves). The cursor moves on a clock
  of its own (`PlayAlongClockComponent`) whichever song view shows. Without a song, the space above the instrument view shows
  how the sound is doing (loading, a failure) and the notes played, with a hint per
  input that is on.
- The screen (`ShellPage`): a song bar on top (recent songs, open, levels, then
  the song's controls, `PlayAlongTransportComponent`, and the view, metronome,
  settings and practice buttons), the song view and instrument view in the middle,
  a status bar at the bottom (the MIDI input, the notes held, the pedal while down,
  the sound and the output, which open the settings on Instruments and on
  Sound). The **settings dialog** holds everything that isn't about
  the song ("Settings", above). Two side panels hold the rest, split
  by the terms above. The **playback panel** on the left
  (`ShellStore.playbackPanelOpen`, open by default, only with a song open):
  the song (`PlayAlongSongDetailsComponent`), its speed (`PlayAlongSpeedComponent`)
  and a card per instrument of the song, drums too, in `music_synth`'s
  `SynthMixerComponent`, the list music_transcriber's mixer is (without its
  whole-mix sound switch, each card given its own sound menu,
  `instrumentPickers`):
  its note count, on or muted (`SoundChannelState.muted`,
  `ShellSongController.setMuted`: playback and accompaniment don't sound it,
  and, while "Hide the instruments switched off" is on in the sheet panel,
  the default, the song view leaves it out, `PlayAlongViewStoreState.mutedParts`),
  an eye that hides it from the sheet and the falling notes while it still
  plays, lighting no key and starting no effect
  (`ShellPerformanceController.performAll`) (`PlayAlongViewController.showPart`, `hiddenParts`, `sheet_music`'s
  `ScoreViewOptionsEntity.hiddenParts`, as music_transcriber's mixer), its sound
  from the same menu as yours (the card's `instrumentPicker`), its volume, and a
  button that opens its presets and controls in a dialog
  (`SoundChannelControlsButtonComponent`), the card being too narrow for them. A
  channel's presets and controls are one component (`SoundChannelControlsComponent`):
  the presets first, with a button that sounds a chord on that channel while held
  (`SoundChordPreviewController`), then volume, the others a row each with a line saying
  what it does, and pitch bend upright beside them. The **practice panel** on the right
  (`ShellStore.practicePanelOpen`, kept with the layout as
  `ScreenViewEntity.practicePanelOpen`) is only about the song, with no tabs
  (`PracticeSongComponent`, made of `ShellPanelSectionComponent`s): how to
  practise first (waiting or live, accompaniment and, while waiting,
  restarting on mistakes: `PlayAlongPracticeComponent`; live, the score and the run that ended),
  then your parts (ticked in their colors, `PracticeInstrumentListComponent`,
  the hands under the first two-staff one, `PlayAlongHandsComponent`), then
  the attempts saved; in a level, the level and its score in place of the
  first two; buttons to pick a level or a song are always on top
  (`PracticePickComponent`). The settings' **Input** section is a tile per input,
  each with a switch, all playable at once (`SettingsInputComponent`): the computer
  keyboard (`SettingsEntity.computerKeyboard`; M still runs the metronome), each MIDI
  keyboard found (one connected at a time) and pitch detection, the microphone
  (`SettingsEntity.microphone`, listening again at start). Say "pitch detection"
  in the UI, never just "pitch". Under them (`SettingsPitchDetectionComponent`):
  which microphone, `MicrophoneInputStore.selected`; while it listens, a tuner, the
  note heard, its frequency and cents off, `MicrophoneTunerComponent` over
  `MicrophoneTunerStore`, apart so only it redraws, with a bar of every note
  sounding, the microphone's, the primary first, and the keys held, each as
  wide as its share of their strengths (`HeardPitchEntity.strength`), always
  drawn, empty in silence, so it keeps its size; the presets and the fine tuning.
  **Instruments** (`SettingsInstrumentsComponent`) is the player's sound: with a song
  open, the selected instrument's or a custom one, `SoundStore.matching`, with
  its presets and controls always there, never in a dialog, disabled while it is the
  instrument's. How things are shown is neither: two panels
  under the song bar, opened from it as the metronome's is, each one row. The
  **view panel** (`ShellStore.viewPanelOpen`): the song view, only with a
  song open, and the virtual instrument (`ShellViewsComponent`), and the
  layout (`ShellLayoutPickerComponent`, named for the notes played while no
  song is open). The **sheet panel**, with a song open
  (`ShellStore.sheetPanelOpen`): the sheet's width (`SheetWidthEnum`:
  page, wide or the whole space, centred, kept with the layout in
  `ScreenViewEntity`), its options (`PlayAlongViewOptionsComponent`) and the
  fingering (`PlayAlongFingeringComponent`). With the microphone on, the violin's
  lanes of notes have the tuner, compact, under them: the note played beside the
  notes coming. The sheet has no margin around it, but a space above
  its first line that scrolls with it (`SheetControlsWidget.clearance`), clear of the
  buttons over it; so has the blank sheet. Both side
  panels are `ShellSidePanelComponent` and stay
  open while playing; with both open, the song bar scrolls sideways. Nothing on the
  screen is grouped by instrument: a new input, sound or view adds its own section
  or item. The panel scrolls a `Column`, not a lazy list: a lazy list moves its
  offset as sections are measured, which shuts any menu open in it.
- Colors: Flutter's default `ThemeData()`, light or dark as the system is or
  as chosen in the settings; no seed color. The sheet follows the theme
  (`ScoreColors.of(..., followTheme: true)`): pitch black in the dark one,
  white paper and black notes in the light one (music_transcriber keeps
  `sheet_music`'s black paper).
- Play-along: `PlayAlongRepositoryImpl` holds the waiting rules (pure, unit-tested);
  `PlayAlongStepModel` turns a score into steps. The cursor moves every frame, so it
  lives in `PlayAlongCursorStore` (the sheet's `ScorePlayhead`), driven by a `Ticker` in
  `PlayAlongClockComponent`, never through `PlayAlongStore`. How the sheet is shown
  (whether note names show, zoom with Ctrl +/−/0, and lines down the page
  or one line scrolled sideways, `horizontal`, whether it scrolls to keep the
  cursor in sight, `follow`, and which hands' staves are shown,
  `hiddenHands`, by the same top-staff rule as the steps) is in
  `PlayAlongViewStore`, as music_transcriber's `SheetViewStore` does; each song
  keeps its own (see "Where practice was left").
- Playback (listening in the code): the song plays every instrument from the cursor, each on its own
  channel (`ShellPerformanceController.performAll`), so they sound and light up like the
  player's notes.
  `PlayAlongPlaybackController.advance` returns the notes to play each frame, and every way out
  of listening (stop, close, opening another song) goes through `ShellController`, so
  that what sounds is let go (the no-stuck-notes rule).
- Hands are picked as left and right, not exclusive (both: all notes waited on),
  or "either", which clears them (`PlayAlongHandsComponent` over
  `PlayAlongHandsEnum`). A step waits on all its notes; with "either hand", on all of one hand's; with
  one hand, only on that hand's, skipping the steps it doesn't play
  (`PlayAlongStepEntity.right`/`left`: the top staff of a part is the right hand, the
  others the left; a one-staff part is either hand's). The choice is in
  `PlayAlongViewStore`.
- Loop: `loopStart`/`loopEnd` in `PlayAlongStoreSuccessState` are when its first and last
  notes start, set at the note at the cursor. Playing goes back at the next note after
  the last (`until`): the waiting stops there (`PlayAlongRepository.start`'s `until`),
  listening loops too. A tap outside the loop moves the cursor there: from before it,
  playing goes on to the loop's end; from after it, to the song's; then back to its
  start. The sheet marks the
  two notes (`ScoreMarkerEntity`, in the sheet scheme's `onSurface` and `error`).
- Live practice (`PlayAlongViewStore.mode`, `PracticeModeEnum.live`): the cursor
  waits on the first note, then runs in tempo; a note struck within the
  precision's `toleranceSeconds` (`PrecisionEntity`, 0.125 s for every song and level)
  of its start (in quarter notes at the tempo and speed), or later while it
  lasts, is played; one unplayed once both are over is missed (drawn in the error color in the falling
  notes), any other is wrong (held red on the keyboard), counted in
  `PlayAlongStoreSuccessState.live` (`LiveScoreEntity`, shown in the status bar).
  The rules are `PlayAlongRepository.startLive`, `strike`, `pass` and
  `upcoming` (pure, unit-tested); a loop comes round waiting on its first note
  again, the count starting over. Not kept with the song's place.
- The scoring is written in `docs/scoring.md`, in statements and tables (no
  pseudocode), which the user edits: read it before changing the scoring, and keep
  it true.
- The score (`LiveScoreEntity.score`, 0 to 100, live only): each note struck
  earns 50% within 1/32 s of its start, 40% within the precision's
  `toleranceSeconds` and 20% later, while it lasts (`PrecisionEntity.credit`); the credits over every note of
  the run (`totalNotes`, from where it starts to where it stops, so it grows from 0 as
  you play), each wrong note adding half a note to them. How long they are held counts too (below). At the song's end it is shown
  in the practice panel, in place of the live score, and in the status bar, until the next
  run (`ui/scoring`, `ScoringLiveComponent`, `ScoringSaveComponent`,
  `PlayAlongStoreSuccessState.result`): never in a bar or message that moves the layout; and kept when it is the best or the player saves it (`ScoreAttemptRepository`, per song
  path, with `shared_preferences`), which needs a run from the first note to
  the last at full speed (`canSaveResult`). The attempt holds the numbers, not
  the notes.
- Of a note's 100 points, 50 are for the press, 25 for holding it and 25 for letting go at
  the right time. Holding earns evenly from its written start, whole by an eighth before
  its end (half of a shorter note; the precision's tolerance when wider); letting go in time is
  within that of its end, early or late. Points are never taken back. They are added
  when it is let go or once that is too late (`heldPastEnd`)
  (`HeldNoteModel`, `NoteHoldEntity`, `PlayAlongRepository.release`, `pedal`, `LiveScoreEntity.held`). A note the
  pedal holds counts as held; one struck again ends at the next strike. Live
  only: while waiting, only the notes struck matter.
  The best run is saved by itself
  (`ScoreAttemptEntity.isBestOf`: whole, against whole runs as fast with the same
  hands); any other only when the player saves it.
- Levels are the piano's (`LevelEntity.instrument`, `LevelInstrumentEnum`, the piano
  unless `levels.json` says otherwise): other instruments will have their own
  levels and scoring. The level open shows in
  the song bar, the levels dialog and the practice panel.
- Levels (`ui/levels`, a dialog with a tile per level): 52 songs from beginner to
  professional, in `app_assets`'s `assets/levels/levels.json` (title,
  composer, tier, file), all scored with the same margins (`LevelEntity`). A level is always live, with both
  hands, at full speed and with no loop. Its stars (50, 75 and 95) come from the best
  attempt saved (`LevelProgressEntity`); none is locked. Opened by
  `SongRepository.loadLevel` under the path `level:<id>`: it isn't a recent
  song and keeps no place. Adding one is a file and an entry in
  `levels.json`; the level repository's test opens them all.
- The blank sheet (`ui/blank_sheet`): without a song, the notes played can
  show on a blank sheet instead of rising, or on both, the sheet above the
  rising notes (`ScreenViewEntity.freePlayView`, `FreePlayViewEnum`, "Notes
  played as" in the view panel), the falling notes'
  equivalent for sheets: the instrument's clefs (`SheetWritingFactory.blank`:
  treble and bass for the piano, treble for the violin, `sheet_music`'s alto
  for the viola) and nothing else. The first note starts a cursor at the
  metronome's tempo (taken while the sheet is blank); after two bars of
  silence it stops, and the next note goes on after the last. Notes from any
  input are written once let go (`blankSheetNotes`, "Write notes"): rounded to
  sixteenths, split at bar lines into tied values, a chord's notes on their
  staves, cut where the next note on the staff starts, accidentals once per
  bar (`SheetWritingFactoryImpl`, pure, unit-tested); and the pitches
  sounding are drawn as dots (`blankSheetDots`, "Draw dots"). Kept cheap:
  the notes' path only records notes down and up; writing and laying out
  happen on the next frame, only when a chord is done or the sheet needs
  more bars; the clock ticks only while the cursor runs; dots closer than a
  32nd and 3 cents to the last of their note are dropped; and after 32 bars
  the sheet starts over. Its buttons (pause, export, the exports folder,
  clear) are always there, disabled until they can act, the same over a
  song's sheet (`SheetControlsWidget`, `ui/app/widgets`). A pause button (`BlankSheetController.togglePause`,
  not kept between runs) writes the notes held, stops the cursor and leaves
  the sheet deaf until it goes on, after the last note. Once stopped, "Export what was played"
  (`SessionExportRepository`) writes the notes and every microphone reading,
  all it heard, as text (`PlayedSessionTextModel`, in letters) to
  "Vaibe Piano exports" in the home folder, and shows the path; a button
  opens that folder in the file manager (`xdg-open`, `open`, `explorer`).
- What you play is drawn on the sheet while you practise
  (`PlayAlongViewStore.trace`, "Draw what I play" in the sheet panel, kept with
  the song's place), whatever the input: every source gives the pitches
  sounding as `HeardPitchEntity`s, and the drawing sees only those
  (`PlayAlongTraceController.sounding`). The microphone gives every pitch of each
  window (`heard`); MIDI, the computer keyboard and the mouse, the notes held
  on a key (`KeysHeldStore`, the shell's), at their exact pitch each frame
  (`ShellSongController.advance`). Each pitch is drawn raw, a soft dot where the cursor is, at its exact pitch
  (`ScoreTracePlacementEnum.pitch`), nothing joining them; a trace per nearest
  note, so each goes on the staff that note is written on (`sheet_music`'s
  `ScoreTraceEntity.dots`). They are kept in `PlayAlongTraceStore` (its `sheet`,
  a `ScoreTraceStore` the sheet repaints from alone, like the cursor) and
  cleared when practice starts again.
  Of the pitches heard together, the tuner shows the primary
  (`PlayAlongTraceController.primary`, the rule `PrimaryPitchFactory.primaryPitch`):
  the one nearest the step's notes or the median of the latest primaries, else
  the strongest; the detection reports every note, the play-along picks.
- What you play over a song is logged too (`PlayAlongSessionStore`: the
  notes and every microphone reading, at the cursor, while not in
  playback; cleared when the song opens or closes) and exported the same
  way, from the same buttons over the song's sheet
  (`PlayAlongSessionController.exportSession`), with the song's notes of your
  parts over that time. There, pause (`togglePause`, through
  `ShellSongController.togglePause` so what sounds is let go) stops
  playback and holds the cursor, the song taking nothing played until it
  goes on; clear (`clearPlayed`) wipes the dots and the log.
- Accompaniment: with `accompaniment` on (`PlayAlongViewStore`), `advance` plays
  the notes of the instruments you don't play and, with one hand practised, the
  other hand's (`PlayAlongNoteEntity.right`/`left`), as the cursor passes them, as
  playback does.
- Restart on mistakes (`PlayAlongViewStore.restartOnMistakes`): a note that isn't the
  step's (nor of the step just played: a late or repeated note of that moment)
  still sounds and is held as wrong (red on the keyboard); letting go of the last one
  goes back to the loop's start, or the bar's without a loop. The practice
  controller feeds the play-along only the player's notes and releases (`play`); what the song plays
  itself only sounds (`_performAll`).
- Synth channels (`SynthChannelEntity`: `input`, and `part(id)` per instrument of
  the song): the player and each of the song's instruments (`SongEntity.instruments`,
  `ScoreInstrumentEntity`) sound on their own channel, with its
  own sound, controls, presets, sustain and voices (`SoloudKeysChannel`, a mixing bus
  each), so the same note can sound on several. `SoundController.setUpSongInstruments`
  follows the song open (`ShellController`), each instrument on the sound
  closest to it (`SoundRepository.chooseSoundsByPart`: the score's `midi-program`, else its
  name through `music_synth`'s `GeneralMidiInstrumentEnum.ofName`; a drum part,
  `ScoreInstrumentEntity.percussion`, the SoundFont's first drum kit), else on
  the player's. A drum part plays in playback and accompaniment, each note
  the General MIDI drum written at its place on the percussion staff
  (`DrumNotationModel`, `PlayAlongNoteEntity.percussion`), but is never
  yours to practise (`SongEntity.pitchedInstruments`), never on the falling
  notes, and lights no key. What the song plays
  comes as `SongEventEntity` (part and event). Channels on the same sound share one
  load (`LoadedSoundsDatasource`), freed once none plays it. With a song open the
  player's sound can match the first instrument they play
  (`SoundStore.matching`, `SoundController.matchPlayerToInstrument`: its sound and controls,
  following their changes).
- Instrument colors: `InstrumentColors` (`ui/app/theme`), a `ThemeExtension` read
  as `context.instrumentColors`, a color per instrument in the score's order. The
  keyboard lights a note the song holds in its instrument's color
  (`HeldNotesStoreState.parts`).
- Sound presets (`ui/sound_presets`): built in (`BuiltInSoundPresetsDatasource`) and
  saved by name with `shared_preferences`; `SoundController.applyPreset` sets every
  control. The current settings can be saved into any of them: a built-in one is
  then kept edited (`editBuiltIn`, marked "(edited)") until restored
  (`restoreBuiltIn`); the last four used are offered first (`used`, `recent`).
  The player's own sound, its controls, the preset they came from and whether
  it matches the instrument are kept between runs (`SoundChoiceRepository`,
  written 400 ms after the last change and by `ShellController.keepBeforeExit`);
  a song's other instruments' are not. The Instruments section names that preset, with "(edited)"
  while the controls differ from it (`SoundPresetEntity.matches`). Reverb and resonance reach 200% (`SoundControlEnum.max`): past 100% the reverb
  is all wet in a larger room, the resonance goes on to the filter's limit; a knob's
  whole turn covers a control's whole range. A key let go fades over the
  SoundFont's own release for that key (`music_synth`'s `KeySampleEntity.release`,
  made a linear fade of 0.28 of it in `KeySampleModel`; 220 ms for the synth
  piano), times the Release control (`SoundControlEnum.release`, MIDI CC 72,
  100% as the sound has it, up to 200%), kept between 10 ms and 6 s
  (`SoloudKeysChannel.releaseFade`): an organ stops at once, a bell rings on.
  How much the touch sets a note's volume is the Velocity control
  (`SoundControlEnum.velocity`): at 0% every note sounds as at a medium touch,
  as a pipe organ does (the built-in organ presets).
  SoLoud's reverb crossfades (its dry is 1 − wet: the note starts softer
  and swells as the room fills); "Reverb under the note" in the settings
  (`SettingsEntity.reverbAdded`, `SynthRepository.setReverbAdded`) lowers
  the wet and raises the bus to match (`SoloudKeysChannel.reverbMix`), so
  the note keeps its full strength with the same reverb under it. The echo
  already adds.
- Export: a `SheetSelectionEntity` (a span of the song and its parts; today the loop,
  or the whole song without one) goes out through `SelectionExportRepository`, one
  `SelectionFormat` strategy per `SelectionExportEnum` (`external/dto/models/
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
  clearing (asked first) sit beside it in the view panel.
- MIDI shortcuts (`ui/midi_shortcuts`, "hot keys" in the UI, a section of the
  settings): anything a MIDI keyboard sends (`MidiTriggerEntity`: a note, a
  controller, or a program with its bank, as a piano's organ button) can be given
  an action (`MidiShortcutEnum`) or a sound (`SoundShortcutEntity`: an
  instrument, a preset, or both), learnt from the next thing pressed and kept with
  `shared_preferences`. A program's bank is the one last picked on its own
  channel (`MidiShortcutsStore.controllers`, by channel and number): a
  keyboard's layer or left hand picks banks on channels of their own. Bank,
  volume and expression controllers are never hot keys. `ShellController` asks `MidiShortcutsController.handle` before sounding a
  MIDI event (a map lookup, on the hot path): a hot key never sounds; the mouse
  and computer keyboard still play that key.
- Speed (in `PlayAlongViewStore`) paces both listening and the cursor.
- The metronome's clock is `packages/metronome`, which knows nothing of the app
  and makes no sound (a tick callback, an awaitable count-in, the ticks between two
  positions, tempo names). "Sync with the music" (`MetronomeController.setSync`)
  takes the song's tempo and beats and starts and stops with it, the manual
  controls disabled and their values kept for when it is off; the clicks come from
  the cursor (`musicMoved`), so they follow its speed and stop while it waits.
  While synced, each beat of the song can have 1, 2, 4 or 8 clicks
  (`MetronomeSettingsEntity.clicksPerSongBeat`, "2×" to "8×"), each a full beat
  (unlike a rhythm, which is quieter between beats); the bar's accent stays where it was
  and the count-in keeps the song's beats.
  Stopping the metronome while synced turns the sync off. The count-in is a stop before
  each try: `ShellController` runs it for `toggleListening`, `startOver` and when a
  mistake sends the song back (not when a loop comes round);
  the song takes no note until its last beat, where the first note may come, and
  the song holds still while it counts.
- Outputs: the engine plays on your sound's device, the quickest. The playback
  or the metronome on another device has its buses tapped
  (`SoloudRoutesDatasource`, `packages/side_outputs`) and played there about
  25 ms later. Each thing that sounds names its `AudioOutputTargetEnum`.
- Note effects (`ui/effects`): light where a note is played and another, in the
  error color, for a wrong one, drawn by fragment shaders (`shaders/*.frag`, the
  pubspec's `shaders:`) over the instrument view
  (`ShellNoteEffectsComponent` places them). The style is a setting
  (`SettingsEntity.effectStyle`, `NoteEffectStyleEnum`: glow, fire, cyber,
  shapes), each its own shader. Every effect follows the sound of the channel
  that played it, read as it is struck (`SoundStore.characterOf`,
  `SoundCharacterEntity`): the reverb (a larger room: echo rings, smoke, more
  frames or shapes), the resonance (sharper, faster), the brightness, the
  chorus or modulation (sway), how the sound's family sustains (an organ's
  holds steady while held, a piano's dies away, a drum's is a hit) and how long
  it rings on once let go (`afterRelease`: the Release control and the reverb's
  tail), which is how long the effect lasts after the key is up. A song's
  left-hand note (`SongEventEntity.hand`, `NoteHandEnum`) draws each style's
  sibling (`uLeftHand`): glow a moon, fire coals, cyber a radar, shapes
  mirrored and hollow; the hands are a lighter and a deeper shade of the
  instrument's color everywhere it shows (`InstrumentColors.ofHand`). The notes'
  path only records the effect; its layer sleeps while there are none; until
  the shaders load, or with "Effects" off in the settings, nothing is drawn. A
  new effect is a shader taking the same uniforms in the same order, using
  them all (`note_glow.frag` lists them), and a `NoteEffectEnum` value.
- The metronome is a panel under the song bar (`ShellStore.metronomeOpen`),
  shut by default; its button shows a dot while it runs. What is seldom changed
  (beats, sound, rhythm, accent) is in the settings' Metronome section.
- Recent songs: `SongRepositoryImpl.load` remembers each song that opens (latest
  first, at most 10, a missing file forgotten), kept with `shared_preferences`
  (`RecentSongsDatasource`). The file dialog opens in the latest song's folder. The list is
  in a side drawer (`PlayAlongRecentStore`), opened from the song bar.
- Previews: a play button under each song of the drawer and of the file dialog, heard
  without opening the song (music_lib's `MediaPlayerController`, one for the app).
  `SongFormatReader` turns any `SongFormat` file into notes, so a new format can be
  previewed too; `PreviewSynthDatasource` plays them on the chosen SoundFont, else the
  built-in synth. Closing the drawer or the dialog stops it.
- The file dialog is `feature_support_lib`'s `CustomFilePicker`, drawn by the app
  (registered in `AppDependencies` with `MediaFilePickerPlugin`), for songs and
  SoundFonts; its texts are in `picker_texts_extensions.dart`.
- Where practice was left (`SongPlaceRepository`): per song file, the step waited on,
  the loop, the parts, the hands, the speed, whether note names show, the zoom, one line or
  many, following the cursor, the hidden hands and the hidden instruments, the
  practice mode, accompaniment and restarting on mistakes, kept with
  `shared_preferences` (all but the first three sit in `PlayAlongViewStore`, set
  from the place when a song opens), and the instruments switched off in the
  playback panel (`SongPlaceEntity.mutedParts`, put back on their channels by
  `ShellSongController` once the song's sounds are set up). Opening a song goes on from there, and the play-along
  opens the latest recent song when it starts, unless it was closed by hand
  (`SongRepository.closed`, `wasOpen`). It is kept from
  `PlayAlongPlaybackController.advance` (a frame, never the notes' path) when practice moves
  to another bar or anything else kept changes, and exactly by `keepPlace` before the
  song closes, another opens or the app quits.
- Song files: one `SongFormat` strategy per file type
  (`external/dto/models/song_formats/`), given to `SongRepositoryImpl` in order; the
  first that takes the extension reads the file. A new type is a new `SongFormat` in
  `AppDependencies` (and a type in pubspec's `feature_open_with:`), nothing else.
- `MidiSongFormat` reads a Standard MIDI File in ticks (`MidiFileReaderModel`)
  and fits it to the same bars as MusicXML (`MidiSongModel`, through
  `MergedStaffBarModel`): a part per track and channel, named by its track
  or its General MIDI program, the notes rounded to sixteenths, the first
  tempo, time and key signatures, black keys spelt by the key's sharps or
  flats; a part with a tenth of its notes on each side of middle C gets two
  staves, the right hand's above; channel 10 is a percussion staff, each drum
  where `DrumNotationModel` reads it back (`MidiDrumPositionModel`).
- `MusicXmlSongFormat` fits MusicXML to what `sheet_music` draws (see
  `MusicXmlSongModel`): one line per staff, with the voices merged and tied
  (`MergedStaffBarModel`); bars of the most common length, a pickup right-aligned, a cadenza
  run over several bars; the first key and tempo; accidentals worked out again against
  that key; tuplets drawn as plain values; repeats played straight through. Checked
  against the 69 scores of github.com/musetrainer/library.

### Routing and dependency injection

- Typed routes over `go_router` (`custom_go_router` package): `XRouteConfig` and
  `XRoute`, registered in `ui/app/app_routes.dart`. Every screen opens from its URL
  alone; inputs are primitives in path and query params.
- `get_it`: datasources and repositories are registered in `AppDependencies._registerAll` as
  `registerFactory<Interface>(() => Impl(locator.get(), ...))`. The audio engine and the MIDI
  reader are process-wide, so register them as lazy singletons and say why in
  the `///` of `AppDependencies._registerAll`.
- Only routes use the service locator. Locator-resolved dependencies are positional
  and typed by interface; everything the caller builds (stores, child controllers) is
  `required` named.
- Configuration is compile time only (`EnvironmentSettings`, `--dart-define-from-file=.env`);
  keys go in `.env` and `example.env`.

### Workspace packages

Copied from music_transcriber; copy any other one from there too rather than writing a
new one:

| Package | Holds |
| --- | --- |
| `app_l10n` | strings (`intl_en.arb`, `intl_pt.arb`), `context.l10n` |
| `app_assets` | bundled assets: the levels' songs (`AppAssetsLevels`), the "Open with" files (`AppAssetsOpenWith`, generated); no SoundFont, it is chosen at run time |
| `side_outputs` | a second, third… audio device fed from a SoLoud bus (C, miniaudio, built by `hook/build.dart`) |
| `metronome` | the clock, count-in and tempo names; no sound, no app |
| `app_design_system` | design-system widgets (not copied yet) |

Shared with the other music apps from `../music_lib` (its own repository and
CLAUDE.md), as a path dependency:

| Package | Holds |
| --- | --- |
| `sheet_music` | the score model, its engraving and `ScoreView` |
| `music_synth` | instruments as samples per key (`KeySampler`: SoundFont, synth piano), `HeldNoteReader`, General MIDI names, the instrument cards |
| `media_playback_components` | the preview player (`MediaPlayerController`, its engines) and its widgets |
| `media_file_picker` | the previews in the file dialog (`MediaFilePickerPlugin`) |
| `pitch_detection` | the pitch of PCM16 audio, its name and MIDI number, notes from it (`PitchNoteTracker`) |

From `../feature_lib`, by path: `feature_auth` (the sign-in pages, their
logic and the session, `AuthAdapter`) and `sandbox_auth_adapter`.

- Change these in `../music_lib`, following its CLAUDE.md (move, don't copy; add
  rather than change). After changing an API, run `flutter analyze` and the tests in
  music_lib and in every app that depends on it (music_transcriber uses
  `music_synth`, violin_app `pitch_detection`).
- `platform_io` (files, processes, the platform, background work; the only
  `dart:io`), `error_handler_with_result` (`Result<T>`, the `Failure` hierarchy),
  `custom_go_router` (typed routes), `feature_file_picker`,
  `feature_custom_file_picker` and `architecture_lints` (a path under `plugins:` in
  `analysis_options.yaml`, not a dependency) come the same way from `../feature_support_lib`;
  change them there.
- What stays here: the live player (`SoloudKeysDatasource`: voices, sustain,
  effects, latency) and the microphone capture (`record`). `music_synth`'s
  `PcmPlayer` renders ~120 ms ahead and only on Linux, too late for a key press.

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
- The sustain rules, the MIDI parsers (ALSA sequencer events, short messages), the
  metronome step, the note recorder, the play-along rules, the score-to-steps model,
  the song formats, the selection formats and the fingering lines are pure logic:
  keep them fully unit-tested through every move.
- Widget tests inject fake repositories and stores. No real MIDI device or audio
  output.

## Code style

- Follow `analysis_options.yaml`: music_transcriber's lints (relative imports, single
  quotes, trailing commas, `prefer_final_locals`, `unawaited_futures`, no `print`).
- **Our linters** (`architecture_lints`, its README lists every rule) are rules, not
  suggestions. Among them:
  - No comments, except `// BUG:`, `// TODO:` and `// REFACTOR:` for what is to be
    discussed with the user, and `///` documentation. A comment means the code
    doesn't read well yet: fix the code first (a name that says it, a named
    local, smaller steps). A `///` is documentation, never a comment in
    disguise; `doc_comment_shape` says what it must look like.
  - No records, with no exception: a class with the same fields, its name ending in
    `Record` (`NoteStartRecord`), in a `records/` folder that holds nothing else.
  - Every class ends with a suffix that says what it is: a widget's (`Component`,
    `Page`, `Tile`…), an immutable class's (`Entity`, `Model`…), and for one with
    fields that change, `Store`, or a worker's (`Player`, `Channel`, `Bus`). The lists
    are in `class_suffixes.dart`.
  - No `abstract final` class, nor one made of static members alone: what its
    methods receive become fields (`MergedStaffBarModel`), or it is received in a
    constructor (`PercussionSynthesizer`). An `abstract` class is a `Datasource`, a
    `Repository`, a `Usecase` or a `Format`.
  - A blank line after every closing `}` that nothing goes on from (not
    after a closure handed to a call, `});`), and before
    every `if`, `for`, `while`, `switch` and `try`. One before the `return` that
    ends a method or a closure, when anything comes before it. One after a local
    variable, unless another variable comes next.
  - No arrow `build` methods or builders: `{ return …; }`.
  - A private method's name has at least two words (`_saveSettings`).
  - An `if`, a ternary or a `while` checks one thing, or two plain ones
    (names, properties, comparisons of names and literals, type tests;
    nothing called, computed or negated with `!`). Anything else goes in a
    local whose name says what is being checked
    (`final isStillSounding = handle != null && isValid(handle);`, then
    `if (isStillSounding)`); never an `if` that only wraps another. An `if`
    asks for what is, never `!x`: a positive name (`isAllowed`), else
    `x == false`; a null check (`x != null`) and `!mounted` are fine.
    No ternary inside another: an `if`/`else`, a `switch` or a named local.
  - A list, set or map's `for` gives one thing per item: no `if` or `for`
    inside it, and no `case` in a collection `if`. Filter first, in a local
    named for what it holds (`final yourParts = parts.where(isYours);`), or
    build it in a loop of statements. A `for` that takes more than one line
    has a blank line between it and the elements beside it.
  - No `MapEntry(...)` pattern: go through `.entries` with a variable named
    for each pair and read `.key` and `.value`, or use `forEach`.
  - Names say what they hold: never a noun that fits anything (`value`,
    `key`, `data`, `item`, `entry`), also when a pattern takes it from a
    field (`MapEntry(key: note, value: start)`, not `MapEntry(:key, :value)`);
    fine only as a one-line closure's parameter. A setter's parameter says
    it too (`set state(XState newState)`). A `bool` asks a question: it
    starts with `is`, `has`, `can`, `should`, `was`, `were`, `does`, `did`,
    `will` or `needs` (`isOn`, `wasAdded`), whatever the words after.
    `i`, `x` and `y` only for numbers.
  - Assets live in `app_assets` alone, never in the app's pubspec.
- Enum types end with `Enum` and live in a file named after them: `SoundFamilyEnum` in
  `sound_family_enum.dart`. Generated code is exempt.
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
- a SoundFont player (`music_synth` + FluidR3);
- MIDI notes and note naming (letters and do re mi);
- real-time audio output on Linux;
- the same architecture and workspace packages.

When one of these pieces is changed here, keep it easy to lift into a shared package
later: no app imports inside it, and a constructor-injected interface. Don't create the
shared package unasked; point out when one would fit.
