import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/settings/note_naming_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/settings/settings_entity.dart';
import 'package:vaibe_piano/src/domain/failures/settings_failure.dart';
import 'package:vaibe_piano/src/ui/settings/controllers/settings_controller.dart';
import 'package:vaibe_piano/src/ui/settings/controllers/settings_store.dart';

import '../../../fakes/fake_repositories.dart';

void main() {
  late FakeSettingsRepository repository;
  late SettingsStore store;
  late SettingsController controller;

  setUp(() {
    repository = FakeSettingsRepository();
    store = SettingsStore();
    controller = SettingsController(repository, store: store);
  });

  test('given do re mi saved '
      'when the settings load '
      'then they succeed with do re mi', () async {
    repository.loaded = const Result.success(
      SettingsEntity(naming: NoteNamingEnum.solfege),
    );
    expect(store.state, isA<SettingsStoreInitialState>());

    await controller.init();

    expect(
      store.state,
      isA<SettingsStoreSuccessState>().having(
        (s) => s.settings.naming,
        'naming',
        NoteNamingEnum.solfege,
      ),
    );
  });

  test('given the settings cannot be read '
      'when they load '
      'then the store fails and the failure is thrown', () async {
    repository.loaded = const Result.failure(
      SettingsFailure('broken', StackTrace.empty),
    );

    await expectLater(controller.init(), throwsA(isA<SettingsFailure>()));

    expect(store.state, isA<SettingsStoreFailureState>());
  });

  test('given the settings loaded '
      'when do re mi is picked '
      'then they are saved and the new settings are emitted', () async {
    await controller.init();
    final emitted = <SettingsStoreState>[];
    store.addListener(() => emitted.add(store.state));

    await controller.setNaming(NoteNamingEnum.solfege);

    expect(repository.saved, [
      const SettingsEntity(naming: NoteNamingEnum.solfege),
    ]);
    expect(emitted, [
      isA<SettingsStoreSuccessState>().having(
        (s) => s.settings,
        'settings',
        const SettingsEntity(naming: NoteNamingEnum.solfege),
      ),
    ]);
  });

  test('given the settings cannot be saved '
      'when do re mi is picked '
      'then the store fails and the failure is thrown', () async {
    await controller.init();
    repository.saving = const Result.failure(
      SettingsFailure('full', StackTrace.empty),
    );

    await expectLater(
      controller.setNaming(NoteNamingEnum.solfege),
      throwsA(isA<SettingsFailure>()),
    );

    expect(store.state, isA<SettingsStoreFailureState>());
  });
}
