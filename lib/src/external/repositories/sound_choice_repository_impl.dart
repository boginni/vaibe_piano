import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/sound/sound_choice_entity.dart';
import '../../domain/dto/entities/sound/sound_control_enum.dart';
import '../../domain/failures/sound_choice_failure.dart';
import '../../domain/repositories/sound_choice_repository.dart';
import '../datasources/sound_choice_datasource.dart';

class SoundChoiceRepositoryImpl implements SoundChoiceRepository {
  SoundChoiceRepositoryImpl(
    this.datasource, {
    this.settle = const Duration(milliseconds: 400),
  });

  final SoundChoiceDatasource datasource;
  final Duration settle;

  SoundChoiceEntity? _waiting;

  @override
  Future<Result<SoundChoiceEntity?>> read() async {
    try {
      final saved = await datasource.read();
      if (saved == null) {
        return const Result.success(null);
      }
      final controls = saved['controls'] as Map<String, dynamic>;
      return Result.success(
        SoundChoiceEntity(
          soundId: saved['sound_id'] as String,
          soundName: saved['sound_name'] as String,
          controls: {
            for (final control in SoundControlEnum.values)
              control: (controls[control.name] as num? ?? control.initial)
                  .toDouble(),
          },
          preset: saved['preset'] as String?,
          matching: saved['matching'] as bool? ?? false,
        ),
      );
    } catch (e, s) {
      return Result.failure(SoundChoiceFailure(e, s));
    }
  }

  @override
  Future<Result<void>> save(SoundChoiceEntity choice) async {
    _waiting = choice;
    await Future<void>.delayed(settle);
    return identical(_waiting, choice) ? flush() : const Result.success();
  }

  @override
  Future<Result<void>> flush() async {
    final choice = _waiting;
    if (choice == null) {
      return const Result.success();
    }
    _waiting = null;
    try {
      await datasource.write({
        'sound_id': choice.soundId,
        'sound_name': choice.soundName,
        'controls': {
          for (final MapEntry(:key, :value) in choice.controls.entries)
            key.name: value,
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
