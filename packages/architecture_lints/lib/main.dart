import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';

import 'src/avoid_mutable_fields.dart';
import 'src/avoid_private_repository_methods.dart';
import 'src/avoid_static_values.dart';

final plugin = ArchitectureLintsPlugin();

class ArchitectureLintsPlugin extends Plugin {
  @override
  String get name => 'architecture_lints';

  @override
  void register(PluginRegistry registry) {
    registry.registerLintRule(AvoidStaticValues());
    registry.registerLintRule(AvoidMutableFields());
    registry.registerLintRule(AvoidPrivateRepositoryMethods());
  }
}
