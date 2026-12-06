import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:sheet_music/sheet_music.dart';

import '../../../domain/dto/entities/note_naming.dart';
import '../../../domain/dto/entities/fingering_paste_entity.dart';
import '../../../domain/dto/entities/fingering_request_mode.dart';
import '../../../domain/dto/entities/play_along_hands.dart';
import '../../../domain/dto/entities/selection_export.dart';
import '../../../domain/dto/entities/song_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../controllers/play_along_view_store.dart';
import 'play_along_fingering_component.dart';
import 'play_along_loop_component.dart';

// Two rows: how the song goes (listen, speed, metronome, loop, start over,
// close), then what is played and shown (parts, hands, note names, zoom).
class PlayAlongBarComponent extends StatelessWidget {
  const PlayAlongBarComponent({
    super.key,
    required this.song,
    required this.parts,
    required this.finished,
    required this.listening,
    required this.metronomeFollows,
    required this.loopStart,
    required this.loopEnd,
    required this.view,
    required this.onTogglePart,
    required this.onHands,
    required this.onOtherHand,
    required this.onRestartOnMistakes,
    required this.onLoopStart,
    required this.onLoopEnd,
    required this.onClearLoop,
    required this.onExport,
    required this.hasFingering,
    required this.onFingering,
    required this.onFingeringExplanation,
    required this.onAskFingering,
    required this.onPasteFingering,
    required this.onRetryFingering,
    required this.onClearFingering,
    required this.onListen,
    required this.onSpeed,
    required this.onMetronome,
    required this.onNoteNames,
    required this.onHorizontal,
    required this.onShowClefs,
    required this.onNaming,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onResetZoom,
    required this.onStartOver,
    this.startOverKey,
    required this.onClose,
  });

  final SongEntity song;
  final Set<String> parts;
  final bool finished;
  final bool listening;
  final bool metronomeFollows;
  final double? loopStart;
  final double? loopEnd;
  final PlayAlongViewStoreState view;
  final ValueChanged<String> onTogglePart;
  final ValueChanged<PlayAlongHands> onHands;
  final ValueChanged<bool> onOtherHand;
  final ValueChanged<bool> onRestartOnMistakes;
  final VoidCallback onLoopStart;
  final VoidCallback onLoopEnd;
  final VoidCallback onClearLoop;
  final ValueChanged<SelectionExport> onExport;
  final bool hasFingering;
  final ValueChanged<bool> onFingering;
  final ValueChanged<bool> onFingeringExplanation;
  final Future<void> Function(FingeringRequestMode mode) onAskFingering;
  final Future<FingeringPasteEntity?> Function() onPasteFingering;
  final Future<void> Function() onRetryFingering;
  final VoidCallback onClearFingering;
  final VoidCallback onListen;
  final ValueChanged<double> onSpeed;
  final VoidCallback onMetronome;
  final ValueChanged<bool> onNoteNames;
  final ValueChanged<bool> onHorizontal;
  final ValueChanged<Set<ClefEntity>> onShowClefs;
  final ValueChanged<NoteNaming> onNaming;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onResetZoom;
  final VoidCallback onStartOver;

  // The MIDI key that starts over, set beside the button.
  final Widget? startOverKey;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = context.textTheme.bodyMedium?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                song.title,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium,
              ),
            ),
            const SizedBox(width: 16),
            Tooltip(
              message: l10n.hear_your_parts_from_the_cursor,
              child: FilledButton.tonalIcon(
                onPressed: onListen,
                icon: Icon(listening ? Icons.stop : Icons.headphones),
                label: Text(listening ? l10n.stop : l10n.listen),
              ),
            ),
            const SizedBox(width: 12),
            Tooltip(
              message: l10n.speed_for_listening_and_playing,
              child: DropdownButton<double>(
                value: view.speed,
                underline: const SizedBox.shrink(),
                items: [
                  for (final speed in PlayAlongViewStoreState.speeds)
                    DropdownMenuItem(
                      value: speed,
                      child: Text(
                        l10n.x_percent_y_bpm(
                          (speed * 100).round(),
                          song.timing.bpmAt(speed),
                        ),
                      ),
                    ),
                ],
                onChanged: (speed) => speed == null ? null : onSpeed(speed),
              ),
            ),
            const SizedBox(width: 12),
            FilterChip(
              avatar: const Icon(Icons.av_timer),
              label: Text(l10n.metronome),
              tooltip: l10n.click_on_the_songs_beats,
              selected: metronomeFollows,
              onSelected: (_) => onMetronome(),
            ),
            const SizedBox(width: 12),
            PlayAlongLoopComponent(
              loopStart: loopStart,
              loopEnd: loopEnd,
              beatsPerBar: song.score.beatsPerBar,
              onStart: onLoopStart,
              onEnd: onLoopEnd,
              onClear: onClearLoop,
              onExport: onExport,
            ),
            const SizedBox(width: 8),
            PlayAlongFingeringComponent(
              shown: view.fingering,
              hasFingering: hasFingering,
              explain: view.fingeringExplanation,
              onShown: onFingering,
              onExplain: onFingeringExplanation,
              onAsk: onAskFingering,
              onPaste: onPasteFingering,
              onRetry: onRetryFingering,
              onClear: onClearFingering,
            ),
            const Spacer(),
            if (finished)
              Text(
                l10n.you_played_it_all,
                style: context.textTheme.titleMedium?.copyWith(
                  color: context.colorScheme.primary,
                ),
              ),
            ?startOverKey,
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
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text(l10n.your_parts, style: muted),
            const SizedBox(width: 8),
            Expanded(
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final part in song.parts)
                    if (song.isPitched(part))
                      FilterChip(
                        label: Text(song.partName(part)),
                        selected: parts.contains(part),
                        onSelected: (_) => onTogglePart(part),
                      ),
                  if (song.hasHands(parts))
                    SegmentedButton<PlayAlongHands>(
                      showSelectedIcon: false,
                      style: const ButtonStyle(
                        visualDensity: VisualDensity.compact,
                      ),
                      segments: [
                        ButtonSegment(
                          value: PlayAlongHands.both,
                          label: Text(l10n.both_hands),
                        ),
                        ButtonSegment(
                          value: PlayAlongHands.either,
                          label: Text(l10n.either_hand),
                          tooltip: l10n.go_on_when_one_hand_plays_its_notes,
                        ),
                        ButtonSegment(
                          value: PlayAlongHands.left,
                          label: Text(l10n.left_hand),
                          tooltip: l10n.wait_only_on_the_left_hands_notes,
                        ),
                        ButtonSegment(
                          value: PlayAlongHands.right,
                          label: Text(l10n.right_hand),
                          tooltip: l10n.wait_only_on_the_right_hands_notes,
                        ),
                      ],
                      selected: {view.hands},
                      onSelectionChanged: (s) => onHands(s.first),
                    ),
                  if (song.hasHands(parts) &&
                      (view.hands == PlayAlongHands.right ||
                          view.hands == PlayAlongHands.left))
                    FilterChip(
                      avatar: const Icon(Icons.headphones),
                      label: Text(l10n.play_the_other_hand),
                      tooltip:
                          l10n.the_song_plays_the_hand_you_are_not_practising,
                      selected: view.otherHand,
                      onSelected: onOtherHand,
                    ),
                  FilterChip(
                    avatar: const Icon(Icons.replay),
                    label: Text(l10n.restart_on_mistakes),
                    tooltip:
                        l10n.a_wrong_note_sounds_letting_go_of_it_goes_back,
                    selected: view.restartOnMistakes,
                    onSelected: onRestartOnMistakes,
                  ),
                ],
              ),
            ),
            SegmentedButton<ClefEntity>(
              multiSelectionEnabled: true,
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
              segments: [
                ButtonSegment(
                  value: ClefEntity.treble,
                  label: Text(l10n.treble_clef),
                  tooltip: l10n.show_the_treble_clef_staves,
                ),
                ButtonSegment(
                  value: ClefEntity.bass,
                  label: Text(l10n.bass_clef),
                  tooltip: l10n.show_the_bass_clef_staves,
                ),
              ],
              selected: {
                ClefEntity.treble,
                ClefEntity.bass,
              }.difference(view.hiddenClefs),
              onSelectionChanged: onShowClefs,
            ),
            const SizedBox(width: 8),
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
