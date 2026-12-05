import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/song_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../controllers/play_along_view_store.dart';

class PlayAlongBarComponent extends StatelessWidget {
  const PlayAlongBarComponent({
    super.key,
    required this.song,
    required this.parts,
    required this.finished,
    required this.listening,
    required this.view,
    required this.onTogglePart,
    required this.onListen,
    required this.onNoteNames,
    required this.onNaming,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onResetZoom,
    required this.onStartOver,
    required this.onClose,
  });

  final SongEntity song;
  final Set<String> parts;
  final bool finished;
  final bool listening;
  final PlayAlongViewStoreState view;
  final ValueChanged<String> onTogglePart;
  final VoidCallback onListen;
  final ValueChanged<bool> onNoteNames;
  final ValueChanged<NoteNaming> onNaming;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onResetZoom;
  final VoidCallback onStartOver;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Flexible(
          child: Text(
            song.title,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.titleMedium,
          ),
        ),
        const SizedBox(width: 16),
        Text(
          l10n.your_parts,
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 8),
        for (final part in song.parts)
          if (song.isPitched(part))
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: FilterChip(
                label: Text(song.partName(part)),
                selected: parts.contains(part),
                onSelected: (_) => onTogglePart(part),
              ),
            ),
        const SizedBox(width: 8),
        Tooltip(
          message: l10n.hear_your_parts_from_the_cursor,
          child: FilledButton.tonalIcon(
            onPressed: onListen,
            icon: Icon(listening ? Icons.stop : Icons.headphones),
            label: Text(listening ? l10n.stop : l10n.listen),
          ),
        ),
        const Spacer(),
        FilterChip(
          avatar: const Icon(Icons.abc),
          label: Text(l10n.note_names),
          tooltip: l10n.write_each_notes_name_above_its_staff,
          selected: view.noteNames,
          onSelected: onNoteNames,
        ),
        if (view.noteNames) ...[
          const SizedBox(width: 8),
          SegmentedButton<NoteNaming>(
            showSelectedIcon: false,
            style: const ButtonStyle(visualDensity: VisualDensity.compact),
            segments: [
              ButtonSegment(
                value: NoteNaming.letters,
                label: Text(l10n.c_d_e),
              ),
              ButtonSegment(
                value: NoteNaming.solfege,
                label: Text(l10n.do_re_mi),
              ),
            ],
            selected: {view.naming},
            onSelectionChanged: (s) => onNaming(s.first),
          ),
        ],
        const SizedBox(width: 8),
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
        const SizedBox(width: 8),
        if (finished)
          Text(
            l10n.you_played_it_all,
            style: context.textTheme.titleMedium?.copyWith(
              color: context.colorScheme.primary,
            ),
          ),
        IconButton(
          tooltip: l10n.start_over,
          onPressed: onStartOver,
          icon: const Icon(Icons.replay),
        ),
        IconButton(
          tooltip: l10n.close_the_song,
          onPressed: onClose,
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }
}
