import 'package:sheet_music/sheet_music.dart';

final class StaffClefRecord {
  const StaffClefRecord({
    required this.clef,
    required this.octavesUp,
  });

  final ClefEnum clef;
  final int octavesUp;
}
