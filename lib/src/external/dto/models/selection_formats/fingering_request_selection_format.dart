import '../../../../domain/dto/entities/selection_export.dart';
import '../../../../domain/dto/entities/sheet_selection_entity.dart';
import '../../../../domain/dto/entities/song_entity.dart';
import 'selection_format.dart';

// The selection as `text` writes it, then a request for fingering, answered
// in the lines FingeringTextModel reads back.
class FingeringRequestSelectionFormat implements SelectionFormat {
  const FingeringRequestSelectionFormat(this.text);

  final SelectionFormat text;

  @override
  SelectionExport get export => SelectionExport.fingeringRequest;

  @override
  String write(SongEntity song, SheetSelectionEntity selection) =>
      '''
${text.write(song, selection)}
Please suggest piano fingering for these notes, for someone learning the piece (1 = thumb, 2 = index, 3 = middle, 4 = ring, 5 = little finger, in both hands). First explain the hand positions, and where the hand shifts, crosses or stretches, and why.

Then end your answer with the fingering in exactly this format, so it can be pasted back into my practice app: a line with only FINGERING, then one line per note or chord struck (leave out notes held on from before), with its hand (RH or LH; for a staff marked either hand, the hand you would use), bar, beat and notes written as above, lowest note first, then a colon and one finger per note in the same order:

FINGERING
RH bar 1 beat 1 C4: 1
RH bar 1 beat 2.5 E4+G4: 3 5
LH bar 1 beat 1 C3+G3: 5 1
''';
}
