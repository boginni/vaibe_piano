## App Assets

Assets shared by the app, served under `packages/app_assets/`.

- Put files in `assets/resources/` (and list the folder under `flutter: assets:` in `pubspec.yaml`), then run `dart run scripts/generate_sources.dart` from this folder to regenerate `AppAssetsResources`.
- `assets/recommendations/soundfonts.json` (`AppAssetsRecommendations.soundFonts`) lists the SoundFonts the app recommends: a title, the website, its icon and a description per language. The app reads it from the repository first, so a change there reaches players without a release; this copy is for when it is offline.
- `assets/levels/` holds the songs of the levels. `levels.json` lists them in order: add a song by putting its file there and an entry in the list. The SoundFont isn't here: it is a file the player chooses in the app.
- `assets/open_with/` (`AppAssetsOpenWith.folder`) is written by `dart run feature_open_with:generate`, run from the app, out of the app's `pubspec.yaml` (its `feature_open_with:` section): the scripts that register the file types, their MIME types and a folder of icons per type. The generator also keeps its folders listed in this `pubspec.yaml`. Don't edit them by hand.
