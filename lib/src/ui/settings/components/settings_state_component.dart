import 'package:flutter/material.dart';

import '../../../domain/dto/entities/settings/settings_entity.dart';
import '../controllers/settings_store.dart';
import 'settings_failure_component.dart';
import 'settings_loading_component.dart';

class SettingsStateComponent extends StatelessWidget {
  const SettingsStateComponent({
    super.key,
    required this.store,
    required this.success,
  });

  final SettingsStore store;
  final Widget Function(SettingsEntity settings) success;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: store,
      builder: (context, state, child) {
        return switch (state) {
          SettingsStoreInitialState() => const SizedBox.shrink(),
          SettingsStoreLoadingState() => const SettingsLoadingComponent(),
          SettingsStoreFailureState(:final failure) => SettingsFailureComponent(
            failure: failure,
          ),
          SettingsStoreSuccessState(:final settings) => success(settings),
        };
      },
    );
  }
}
