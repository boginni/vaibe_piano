import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/sound/sound_choice_entity.dart';
import '../../domain/dto/entities/sound/sound_control_enum.dart';
import '../../domain/failures/sound_choice_failure.dart';
import '../../domain/repositories/sound_choice_repository.dart';
import '../datasources/sound_choice_datasource.dart';
import '../stores/sound_choice_save_store.dart';

class SoundChoiceRepositoryImpl implements SoundChoiceRepository {
  const SoundChoiceRepositoryImpl(
    this.datasource, {
    required this.store,
    this.settle = const Duration(milliseconds: 400),
  });

  final SoundChoiceDatasource datasource;
  final SoundChoiceSaveStore store;
  final Duration settle;

  @override
  Future<Result<SoundChoiceEntity?>> read() async {
    try {
      final savedChoice = await datasource.read();

      if (savedChoice == null) {
        return const Result.success(null);
      }

      final controls = savedChoice['controls'] as Map<String, dynamic>;

      return Result.success(
        SoundChoiceEntity(
          soundId: savedChoice['sound_id'] as String,
          soundName: savedChoice['sound_name'] as String,
          controls: {
            for (final control in SoundControlEnum.values)
              control: (controls[control.name] as num? ?? control.initial)
                  .toDouble(),
          },
          preset: savedChoice['preset'] as String?,
          matching: savedChoice['matching'] as bool? ?? false,
        ),
      );
    } catch (e, s) {
      return Result.failure(SoundChoiceFailure(e, s));
    }
  }

  @override
  Future<Result<void>> save(SoundChoiceEntity choice) async {
    store.unsaved = choice;
    await Future<void>.delayed(settle);

    return identical(store.unsaved, choice) ? flush() : const Result.success();
  }

  @override
  Future<Result<void>> flush() async {
    final choice = store.unsaved;

    if (choice == null) {
      return const Result.success();
    }

    store.unsaved = null;

    try {
      await datasource.write({
        'sound_id': choice.soundId,
        'sound_name': choice.soundName,
        'controls': {
          for (final controlSetting in choice.controls.entries)
            controlSetting.key.name: controlSetting.value,
        },
        'preset': choice.preset,
        'matching': choice.matching,
      });

      return const Result.success();
    } catch (e, s) {
      return Result.failure(SoundChoiceFailure(e, s));
    }
  }
}
