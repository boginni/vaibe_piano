import 'package:media_playback_components/media_playback_components.dart';

class FakeMediaEngine implements MediaEngine {
  final opened = <String>[];

  @override
  bool supports(MediaEntity media) => true;

  @override
  Future<MediaPlayback> open(MediaEntity media) async {
    opened.add(media.path);
    return _FakePlayback();
  }
}

class _FakePlayback implements MediaPlayback {
  @override
  Duration get length => const Duration(seconds: 10);

  @override
  Future<void> play({
    required Duration from,
    required void Function(Duration position) onPosition,
    required void Function() onEnd,
    required void Function(Object error, StackTrace stack) onError,
  }) async {}

  @override
  void stop() {}

  @override
  void close() {}
}
