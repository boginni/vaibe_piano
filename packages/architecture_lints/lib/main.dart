import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';

import 'src/avoid_comments.dart';
import 'src/avoid_constructor_logic.dart';
import 'src/avoid_controllers_in_components.dart';
import 'src/avoid_hardcoded_text.dart';
import 'src/avoid_implementation_types.dart';
import 'src/avoid_mutable_fields.dart';
import 'src/avoid_one_letter_names.dart';
import 'src/avoid_private_repository_methods.dart';
import 'src/avoid_records.dart';
import 'src/avoid_static_values.dart';
import 'src/avoid_widget_methods.dart';
import 'src/avoid_widget_variables.dart';
import 'src/const_controllers.dart';
import 'src/enum_names.dart';
import 'src/handle_every_result.dart';
import 'src/locator_only_in_routes.dart';
import 'src/max_lines.dart';
import 'src/name_what_it_is.dart';
import 'src/one_class_per_ui_file.dart';
import 'src/repository_returns_result.dart';
import 'src/respect_layers.dart';
import 'src/result_variable_suffix.dart';
import 'src/space_out_methods.dart';
import 'src/store_starts_initial.dart';
import 'src/store_state_names.dart';
import 'src/use_caught_error.dart';

final plugin = ArchitectureLintsPlugin();

class ArchitectureLintsPlugin extends Plugin {
  @override
  String get name => 'architecture_lints';

  @override
  void register(PluginRegistry registry) {
    registry.registerLintRule(AvoidStaticValues());
    registry.registerLintRule(AvoidMutableFields());
    registry.registerLintRule(AvoidPrivateRepositoryMethods());
    registry.registerLintRule(StoreStateNames());
    registry.registerLintRule(StoreStartsInitial());
    registry.registerLintRule(ResultVariableSuffix());
    registry.registerLintRule(RepositoryReturnsResult());
    registry.registerLintRule(HandleEveryResult());
    registry.registerLintRule(UseCaughtError());
    registry.registerLintRule(ConstControllers());
    registry.registerLintRule(AvoidControllersInComponents());
    registry.registerLintRule(RespectLayers());
    registry.registerLintRule(AvoidImplementationTypes());
    registry.registerLintRule(AvoidConstructorLogic());
    registry.registerLintRule(OneClassPerUiFile());
    registry.registerLintRule(EnumNames());
    registry.registerLintRule(AvoidRecords());
    registry.registerLintRule(AvoidComments());
    registry.registerLintRule(AvoidWidgetMethods());
    registry.registerLintRule(MaxLines());
    registry.registerLintRule(SpaceOutMethods());
    registry.registerLintRule(NameWhatItIs());
    registry.registerLintRule(AvoidOneLetterNames());
    registry.registerLintRule(LocatorOnlyInRoutes());
    registry.registerLintRule(AvoidHardcodedText());
    registry.registerLintRule(AvoidWidgetVariables());
  }
}
