# Lint implementation: vaibe_piano

Checked against `feature_support_lib` at `8f8b434` (architecture_lints, CHANGELOG "Unreleased").

## Result: nothing to change in the app

- `analysis_options.yaml` already turns on every rule that `lib/main.dart` registers
  (49 rules, the new ones included: `max_two_plain_checks`, `avoid_if_wrapping_if`,
  `avoid_nested_ternary`, `plain_collection_elements`, `avoid_map_entry_pattern`,
  `blank_line_around_collection_for`, `doc_comment_shape`, `avoid_negated_if`,
  `assets_in_assets_package`, `data_store_holds_state`, `factory_without_io`,
  `repository_methods_return_future`, `repository_takes_no_functions`).
- `dart analyze` finds no issues, and `flutter test` passes all 531 tests.
- To check that the plugin really runs (a silent plugin would also say "No issues"), I
  added a scratch file with a nested ternary, `!isOn`, and `data`/`value` names. The
  analysis reported 8 issues from `name_what_it_is`, `avoid_nested_ternary`,
  `avoid_negated_if` and the blank-line rules. I then deleted the file.
- Gotcha: `dart analyze lib/src/<folder>` (a subfolder alone) printed "No issues found"
  for that same scratch file. The plugin seems to report only when the analysis starts
  at the project root. Worth adding to the README, or fixing, since checking just one
  folder is a natural thing to do.

## Gap: the workspace packages are never linted

`analysis_options.yaml` excludes `packages/**`, and no package has its own
`analysis_options.yaml`. With that line removed, `dart analyze` finds **73 issues**:
metronome 40, side_outputs 16, app_assets 15, app_l10n 2.

| Rule | Count |
| --- | --- |
| avoid_comments | 17 |
| class_says_what | 11 |
| blank_line_after_variables | 10 |
| name_what_it_is | 9 |
| blank_line_before_control_flow | 7 |
| avoid_static_classes | 6 |
| private_method_says_what | 4 |
| blank_line_after_brace | 4 |
| doc_comment_shape | 2 |
| max_two_plain_checks, avoid_negated_if, blank_line_before_last_return | 1 each |

I didn't fix these. Each needs a decision first:

- `class_says_what` would rename the packages' public API: `Metronome` (→ `MetronomePlayer`?),
  `MetronomeTempo`, `MetronomeTick`, `SideOutputs`. Packages are meant to be "exportable as
  is", so it's unclear whether app naming rules should apply to them.
- `avoid_static_classes` and `class_says_what` on `AppAssetsImages`, `AppAssetsLevels`,
  `AppAssetsRecommendations`, `AppAssetsResources`, and on `AppAssetsOpenWith`, which
  `feature_open_with:generate` produces. These are asset-path holders made of
  static constants. They look like a case the rule should exempt (an "assets" role, or
  generated files), not code to rewrite. The same goes for `AppL10n` (the
  localizations' abstract static entry point).
- The rest (comments, blank lines, names, `!running` in `metronome.dart:50`) are
  mechanical and could be fixed whenever the packages are brought under the lints.

Suggestion: give each workspace package an `analysis_options.yaml` that turns the
plugin on, with the style rules (blank lines, comments, names, ifs) and without the
app-architecture rules (`class_says_what`, `avoid_static_classes`, layers). Then fix
the mechanical findings. Alternatively, make `class_says_what` and
`avoid_static_classes` skip generated files and pure static-constant holders.
