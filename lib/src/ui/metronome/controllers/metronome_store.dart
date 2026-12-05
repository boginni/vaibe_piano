import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/metronome_settings_entity.dart';

class MetronomeStore extends ChangeNotifier
    implements ValueListenable<MetronomeStoreState> {
  MetronomeStoreState _state = MetronomeStoreState.stopped(
    const MetronomeSettingsEntity(),
  );

  MetronomeStoreState get state => _state;

  set state(MetronomeStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  MetronomeStoreState get value => _state;
}

sealed class MetronomeStoreState {
  const MetronomeStoreState();

  factory MetronomeStoreState.stopped(MetronomeSettingsEntity settings) =
      MetronomeStoreStoppedState;

  factory MetronomeStoreState.running(
    MetronomeSettingsEntity settings, {
    int? beat,
    bool following,
  }) = MetronomeStoreRunningState;

  MetronomeSettingsEntity get settings;

  MetronomeStoreState withSettings(MetronomeSettingsEntity settings);
}

class MetronomeStoreStoppedState extends MetronomeStoreState {
  const MetronomeStoreStoppedState(this.settings);

  @override
  final MetronomeSettingsEntity settings;

  @override
  MetronomeStoreState withSettings(MetronomeSettingsEntity settings) =>
      MetronomeStoreStoppedState(settings);
}

class MetronomeStoreRunningState extends MetronomeStoreState {
  const MetronomeStoreRunningState(
    this.settings, {
    this.beat,
    this.following = false,
  });

  @override
  final MetronomeSettingsEntity settings;

  // The beat of the bar that last sounded.
  final int? beat;

  // Clicking on a song's beats, as its cursor passes them, instead of on
  // its own clock.
  final bool following;

  @override
  MetronomeStoreState withSettings(MetronomeSettingsEntity settings) =>
      MetronomeStoreRunningState(settings, beat: beat, following: following);
}
