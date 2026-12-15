import 'dart:math' as math;
import 'dart:typed_data';

import 'package:media_playback_components/media_playback_components.dart';
import 'package:music_synth/music_synth.dart';
import 'package:platform_io/platform_io.dart';

import '../../../../domain/dto/entities/play_along/song_entity.dart';
import '../play_along_note_model.dart';
import 'song_format.dart';

/// Lets a song be heard from its file, without opening it as a score.
class SongFormatReader implements SongReader {
  const SongFormatReader(this.readFile, this.formats, this.background);

  final Future<Uint8List> Function(String path) readFile;
  final List<SongFormat> formats;
  final BackgroundWorkDatasource background;

  @override
  bool supports(MediaEntity media) => _formatOf(media) != null;

  @override
  Future<SongRendering> open(MediaEntity media, SongSynth synth) async {
    final format = _formatOf(media)!;
    final bytes = await readFile(media.path);
    final name = media.name;

    return synth.openSong(await _readNotes(format, bytes, name));
  }

  SongFormat? _formatOf(MediaEntity media) =>
      formats.where((f) => f.extensions.contains(media.extension)).firstOrNull;

  Future<SynthSongEntity> _readNotes(
    SongFormat format,
    Uint8List bytes,
    String name,
  ) => background.run(() => toSynth(format.read(bytes, fileName: name)));

  static SynthSongEntity toSynth(SongEntity song) {
    final notes = {
      for (final part in song.parts)
        if (song.isPitched(part))
          part: PlayAlongNoteModel.fromScore(song.score, parts: {part}),
    };

    final starts = [
      for (final part in notes.values)
        for (final note in part) note.start,
    ];
    final lead = starts.isEmpty
        ? 0.0
        : song.timing.secondsAt(starts.reduce(math.min));

    return SynthSongEntity(
      tracks: [
        for (final MapEntry(key: part, value: notes) in notes.entries)
          SynthSongTrackEntity(
            program:
                song.programs[part] ??
                GeneralMidiInstrumentEnum.ofName(
                  song.partName(part),
                )?.program ??
                0,
            notes: Float64List.fromList([
              for (final note in notes) ...[
                song.timing.secondsAt(note.start) - lead,
                song.timing.secondsAt(note.end) - lead,
                note.note.toDouble(),
              ],
            ]),
          ),
      ],
    );
  }
}
