import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/play_along/practice_mode_enum.dart';
import '../../app/extensions/context_extensions.dart';
import '../controllers/play_along_store.dart';
import '../controllers/play_along_view_store.dart';

class PlayAlongLiveScoreComponent extends StatelessWidget {
  const PlayAlongLiveScoreComponent({
    super.key,
    required this.songStore,
    required this.sheetStore,
  });

  final PlayAlongStore songStore;
  final PlayAlongViewStore sheetStore;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([songStore, sheetStore]),
    builder: (context, child) {
      final state = songStore.state;
      if (state is! PlayAlongStoreReadyState ||
          state.listening ||
          (state.live.judged == 0 && state.live.wrong == 0) ||
          (state.level == null &&
              sheetStore.state.mode != PracticeModeEnum.live)) {
        return const SizedBox.shrink();
      }
      final live = state.live;
      return Text(
        '${context.l10n.score_x(live.score)} · '
        '${context.l10n.x_of_y_in_time_z_wrong(live.inTime, live.judged, live.wrong)}',
        style: context.textTheme.titleSmall,
      );
    },
  );
}
