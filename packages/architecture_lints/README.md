# architecture_lints

The rules of this app's `CLAUDE.md` that can be checked without judgement,
shown by `dart analyze` and the IDE. `flutter analyze` doesn't show them. Only
`lib/` is checked. To try the app without a rule, set it to `false` under
`plugins:` in `analysis_options.yaml`.

| Rule | What must be true |
| --- | --- |
| **Stores** | |
| `store_state_names` | a class that extends a `StoreState` is its Initial, Loading, Empty, Success or Failure |
| `store_starts_initial` | a store's `StoreState` field begins with `.initial()` |
| **Results and errors** | |
| `result_variable_suffix` | a variable holding a `Result` is named `result`, or ends with `Result` (`soundResult`) |
| `repository_returns_result` | a repository's method that returns a `Future` returns a `Future<Result>` |
| `handle_every_result` | a `Result` is never thrown away, nor passed to `unawaited` |
| `use_caught_error` | a `catch` uses the error it caught, or rethrows it |
| **Layers** | |
| `respect_layers` | `ui` doesn't import `external`, `external` doesn't import `ui`, `domain` imports neither, nor Flutter |
| `avoid_implementation_types` | a field or parameter is never typed as an `Impl` |
| `locator_only_in_routes` | only a `*_route.dart` file and `main.dart` use `AppDependencies` |
| **Controllers, datasources, repositories** | |
| `const_controllers` | a controller's constructor is `const` |
| `avoid_static_values` | none of them has a static value |
| `avoid_mutable_fields` | none of them has a field that can change |
| `avoid_private_repository_methods` | a repository has no private method |
| **Widgets** | |
| `avoid_controllers_in_components` | a component or widget holds none of the app's controllers or repositories (Flutter's and packages' are fine) |
| `one_class_per_ui_file` | a file in `components/` or `pages/` has one class, and its `State` |
| `avoid_widget_variables` | a `State` has no field that can change |
| `avoid_widget_methods` | only `build`, and what a framework asks to override, returns widgets |
| `avoid_hardcoded_text` | a `Text` has no words written in the code |
| **Everywhere** | |
| `avoid_constructor_logic` | a constructor has no body, except the factories of entities and models |
| `avoid_records` | there are no records, neither as a type nor as a value, except the one a `switch` looks at |
| `max_lines` | a class has at most 200 lines, a method 50, a `build` 100; blank lines and comments don't count; entities, models and `app_dependencies.dart` can be longer |
| `space_out_methods` | a method of more than 6 lines has 3 blank lines for every 10 lines of code inside it, or one between all its statements if that is fewer |
| `name_what_it_is` | a variable or parameter is never just a word that leaves out the noun (`saved`, `left`, `at`); the words are in `words_without_noun.dart`. Fine for a `bool`, and `from`, `to` and `until` as named parameters |
| `avoid_one_letter_names` | no one-letter names, except `i` and in one-line closures |
| `avoid_comments` | there are no comments but `///`, `// TODO` and `// ignore:` |
| `enum_names` | an enum ends with `Enum`, in a file named after it |

## What to do with a comment

`avoid_comments` never means deleting what the comment knows:

| The comment says | It should be |
| --- | --- |
| A limit: `// 0 to 127.` | an `assert` in the constructor: our own mistake. Data from outside is checked once, where it comes in |
| A unit: `// in seconds` | the name or the type: `gateSeconds`, `Duration` |
| Something worked out from other fields | a getter, so that it can't disagree with them |
| What it is: `// The program that last picked a hot key` | the name: `lastHotKeyProgram` |
| What null means: `// With null, for everything` | a method or a class for that case |
| Why it is odd: `// install.sh deletes this folder` | `///`, as no name can say it |

`analysis_server_plugin` and `analyzer` are pinned to the versions that match
the Dart SDK. With others the plugin can compile and report nothing: after
upgrading, write a bad class and check that it is still warned about.
