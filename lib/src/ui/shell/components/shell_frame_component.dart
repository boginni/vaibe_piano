import 'package:flutter/material.dart';

import '../../play_along/controllers/play_along_store.dart';
import '../controllers/shell_store.dart';

class ShellFrameComponent extends StatelessWidget {
  const ShellFrameComponent({
    super.key,
    required this.playbackPanel,
    required this.center,
    required this.practicePanel,
    required this.shellStore,
    required this.songStore,
    required this.onCloseSidePanels,
    this.panelsOverFrom = 900,
  });

  final ShellStore shellStore;

  final PlayAlongStore songStore;
  final VoidCallback onCloseSidePanels;

  final Widget playbackPanel;
  final Widget center;
  final Widget practicePanel;

  final double panelsOverFrom;

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.sizeOf(context).width < panelsOverFrom;

    if (isNarrow) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(child: center),
          ListenableBuilder(
            listenable: Listenable.merge([shellStore, songStore]),
            builder: (context, child) {
              final hasSong = songStore.state is PlayAlongStoreSuccessState;
              final isAnyOpen =
                  hasSong && shellStore.playbackPanelOpen ||
                  shellStore.practicePanelOpen;

              if (isAnyOpen == false) {
                return const SizedBox.shrink();
              }

              return Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onCloseSidePanels,
                  child: ColoredBox(
                    color: Theme.of(context).colorScheme.scrim.withValues(
                      alpha: 0.32,
                    ),
                  ),
                ),
              );
            },
          ),
          Positioned(top: 0, bottom: 0, left: 0, child: playbackPanel),
          Positioned(top: 0, bottom: 0, right: 0, child: practicePanel),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        playbackPanel,
        Expanded(child: center),
        practicePanel,
      ],
    );
  }
}
