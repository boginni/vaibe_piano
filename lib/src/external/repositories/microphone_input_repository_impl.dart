import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/devices/heard_pitch_entity.dart';
import '../../domain/dto/entities/devices/microphone_entity.dart';
import '../../domain/dto/entities/midi_event.dart';
import '../../domain/dto/entities/devices/pitch_settings_entity.dart';
import '../../domain/failures/microphone_failure.dart';
import '../../domain/repositories/microphone_input_repository.dart';
import '../audio/microphone_note_listener.dart';
import '../datasources/microphone_datasource.dart';
import '../datasources/pitch_settings_datasource.dart';
import '../dto/models/pitch_settings_model.dart';
import '../stores/microphone_listening_store.dart';

class MicrophoneInputRepositoryImpl implements MicrophoneInputRepository {
  const MicrophoneInputRepositoryImpl(
    this.microphone,
    this.noteListener,
    this.pitchSettings, {
    required this.store,
  });

  final MicrophoneDatasource microphone;
  final MicrophoneNoteListener noteListener;
  final PitchSettingsDatasource pitchSettings;
  final MicrophoneListeningStore store;

  @override
  Future<Result<List<MicrophoneEntity>>> listMicrophones() async {
    try {
      return Result.success([
        for (final device in await microphone.list())
          MicrophoneEntity(id: device.id, name: device.label),
      ]);
    } catch (e, s) {
      return Result.failure(MicrophoneFailure(e, s));
    }
  }

  @override
  Future<Result<void>> startListening({MicrophoneEntity? device}) async {
    final stopResult = await stopListening();

    if (stopResult.isFailure) {
      return stopResult;
    }

    try {
      final hasPermission = await microphone.hasPermission();

      if (hasPermission == false) {
        return Result.failure(
          MicrophoneFailure(
            'permission denied',
            StackTrace.current,
            denied: true,
          ),
        );
      }

      final stream = await microphone.start(
        id: device?.id,
        label: device?.name,
      );

      noteListener.start(
        onEvent: store.notes.add,
        onPitch: (pitches) => store.pitches.add(Result.success(pitches)),
      );
      store.subscription = stream.listen(
        noteListener.hear,
        onError: (Object error, StackTrace stackTrace) async {
          final stopResult = await stopListening();

          if (stopResult.isFailure) {
            store.pitches.add(Result.failure(stopResult.failure));
          }

          store.pitches.add(
            Result.failure(MicrophoneFailure(error, stackTrace)),
          );
        },
      );

      return const Result.success();
    } catch (e, s) {
      return Result.failure(MicrophoneFailure(e, s));
    }
  }

  @override
  Stream<MidiEvent> watchNotes() => store.notes.stream;

  @override
  Stream<Result<List<HeardPitchEntity>>> watchPitches() => store.pitches.stream;

  @override
  Future<Result<void>> stopListening() async {
    final subscription = store.subscription;

    store.subscription = null;

    if (subscription == null) {
      return const Result.success();
    }

    try {
      await subscription.cancel();

      noteListener.stop();
      await microphone.stop();

      return const Result.success();
    } catch (e, s) {
      return Result.failure(MicrophoneFailure(e, s));
    }
  }

  @override
  Future<Result<void>> usePitchSettings(PitchSettingsEntity settings) async {
    try {
      noteListener.useSettings(settings);

      return const Result.success();
    } catch (e, s) {
      return Result.failure(MicrophoneFailure(e, s));
    }
  }

  @override
  Future<Result<PitchSettingsEntity>> savedPitchSettings() async {
    try {
      final json = await pitchSettings.read();

      return Result.success(
        json == null
            ? const PitchSettingsEntity()
            : PitchSettingsModel.fromJson(json),
      );
    } catch (e, s) {
      return Result.failure(MicrophoneFailure(e, s));
    }
  }

  @override
  Future<Result<void>> savePitchSettings(PitchSettingsEntity settings) async {
    try {
      await pitchSettings.write(PitchSettingsModel.toJson(settings));
      return const Result.success();
    } catch (e, s) {
      return Result.failure(MicrophoneFailure(e, s));
    }
  }
}
