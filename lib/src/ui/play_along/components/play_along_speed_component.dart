import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/song_entity.dart';
import '../controllers/play_along_view_store.dart';

// How fast the song goes, for listening and playing, with its tempo.
class PlayAlongSpeedComponent extends StatelessWidget {
  const PlayAlongSpeedComponent({
    super.key,
    required this.song,
    required this.speed,
    required this.onSpeed,
  });

  final SongEntity song;
  final double speed;
  final ValueChanged<double> onSpeed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(child: Text(l10n.speed)),
        Tooltip(
          message: l10n.speed_for_listening_and_playing,
          child: DropdownButton<double>(
            value: speed,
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
      ],
    );
  }
}
