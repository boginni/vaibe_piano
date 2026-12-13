# architecture_lints

Warnings for this app's architecture, shown by `dart analyze` and the IDE.
`flutter analyze` doesn't show them. Only `lib/` is checked, and a class is
recognised by how its name ends.

| Rule | Where | What it warns about |
| --- | --- | --- |
| `avoid_static_values` | controllers, datasources, repositories | a static value |
| `avoid_mutable_fields` | controllers, datasources, repositories | a field that can change |
| `avoid_private_repository_methods` | repositories | a private method |

Enabled by the `plugins:` block of `analysis_options.yaml`.

`analysis_server_plugin` and `analyzer` are pinned to the versions that match
the Dart SDK. With others the plugin can compile and report nothing: after
upgrading, write a bad class and check that it is still warned about.
