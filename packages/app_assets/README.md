## App Assets

Assets shared by the app, served under `packages/app_assets/`.

- Put files in `assets/resources/` (and list the folder under `flutter: assets:` in `pubspec.yaml`), then run `dart run scripts/generate_sources.dart` from this folder to regenerate `AppAssetsResources`.
- `assets/levels/` holds the songs of the levels. `levels.json` lists them in order: add a song by putting its file there and an entry in the list. The SoundFont isn't here: it is a file the player chooses in the app.
