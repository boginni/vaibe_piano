import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/note_naming_enum.dart';
import '../../../domain/dto/entities/play_along_hands_enum.dart';
import '../controllers/play_along_view_store.dart';

// How the sheet looks: which staves, following the cursor, note names, one
// line or many, zoom.
// Laid out in a row.
class PlayAlongViewOptionsComponent extends StatelessWidget {
  const PlayAlongViewOptionsComponent({
    super.key,
    required this.view,
    required this.onShowHands,
    required this.onNoteNames,
    required this.onNaming,
    required this.onHorizontal,
    required this.onFollow,
    required this.onTrace,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onResetZoom,
  });

  final PlayAlongViewStoreState view;
  final ValueChanged<Set<PlayAlongHandsEnum>> onShowHands;
  final ValueChanged<bool> onNoteNames;
  final ValueChanged<NoteNamingEnum> onNaming;
  final ValueChanged<bool> onHorizontal;
  final ValueChanged<bool> onFollow;
  final ValueChanged<bool> onTrace;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onResetZoom;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SegmentedButton<PlayAlongHandsEnum>(
          multiSelectionEnabled: true,
          style: const ButtonStyle(visualDensity: VisualDensity.compact),
          segments: [
            ButtonSegment(
              value: PlayAlongHandsEnum.right,
              label: Text(l10n.right_staff),
              tooltip: l10n.show_the_right_hands_staff,
            ),
            ButtonSegment(
              value: PlayAlongHandsEnum.left,
              label: Text(l10n.left_staff),
              tooltip: l10n.show_the_left_hands_staff,
            ),
          ],
          selected: {
            PlayAlongHandsEnum.right,
            PlayAlongHandsEnum.left,
          }.difference(view.hiddenHands),
          onSelectionChanged: onShowHands,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilterChip(
              avatar: const Icon(Icons.my_location),
              label: Text(l10n.follow_the_cursor),
              tooltip: l10n.the_sheet_scrolls_to_keep_the_cursor_in_sight,
              selected: view.follow,
              onSelected: onFollow,
            ),
            FilterChip(
              avatar: const Icon(Icons.gesture),
              label: Text(l10n.draw_what_i_play),
              tooltip: l10n
                  .draws_each_note_you_play_on_the_sheet_as_you_play_it_bent_by_how_far_off_tune_it_is,
              selected: view.trace,
              onSelected: onTrace,
            ),
            FilterChip(
              avatar: const Icon(Icons.abc),
              label: Text(l10n.note_names),
              tooltip: l10n.write_each_notes_name_above_its_staff,
              selected: view.noteNames,
              onSelected: onNoteNames,
            ),
            if (view.noteNames)
              SegmentedButton<NoteNamingEnum>(
                showSelectedIcon: false,
                style: const ButtonStyle(visualDensity: VisualDensity.compact),
                segments: [
                  ButtonSegment(
                    value: NoteNamingEnum.letters,
                    label: Text(l10n.c_d_e),
                  ),
                  ButtonSegment(
                    value: NoteNamingEnum.solfege,
                    label: Text(l10n.do_re_mi),
                  ),
                ],
                selected: {view.naming},
                onSelectionChanged: (s) => onNaming(s.first),
              ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: l10n.one_line_scrolled_sideways,
              isSelected: view.horizontal,
              onPressed: () => onHorizontal(!view.horizontal),
              icon: const Icon(Icons.view_stream),
              selectedIcon: const Icon(Icons.view_column),
            ),
            IconButton(
              tooltip: l10n.zoom_out,
              onPressed: view.canZoomOut ? onZoomOut : null,
              icon: const Icon(Icons.zoom_out),
            ),
            TextButton(
              onPressed: onResetZoom,
              child: Text('${(view.zoom * 100).round()}%'),
            ),
            IconButton(
              tooltip: l10n.zoom_in,
              onPressed: view.canZoomIn ? onZoomIn : null,
              icon: const Icon(Icons.zoom_in),
            ),
          ],
        ),
      ],
    );
  }
}
