import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/play_along/fingering_paste_entity.dart';
import '../../../domain/dto/entities/play_along/fingering_request_mode_enum.dart';
import '../../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../../domain/dto/entities/shell/sheet_width_enum.dart';
import '../../play_along/components/play_along_fingering_component.dart';
import '../../play_along/components/play_along_view_options_component.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../play_along/controllers/play_along_view_store.dart';
import '../controllers/shell_store.dart';
import 'shell_drop_panel_component.dart';

class ShellSheetPanelComponent extends StatelessWidget {
  const ShellSheetPanelComponent({
    super.key,
    required this.shellStore,
    required this.songStore,
    required this.sheetStore,
    required this.onSheetWidth,
    required this.onShowHands,
    required this.onNoteNames,
    required this.onHorizontal,
    required this.onFollow,
    required this.onHideMuted,
    required this.onTrace,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onResetZoom,
    required this.onFingering,
    required this.onFingeringExplanation,
    required this.onAskFingering,
    required this.onPasteFingering,
    required this.onRetryFingering,
    required this.onClearFingering,
  });

  final ShellStore shellStore;
  final PlayAlongStore songStore;
  final PlayAlongViewStore sheetStore;
  final ValueChanged<SheetWidthEnum> onSheetWidth;
  final ValueChanged<Set<PlayAlongHandsEnum>> onShowHands;
  final ValueChanged<bool> onNoteNames;
  final ValueChanged<bool> onHorizontal;
  final ValueChanged<bool> onFollow;
  final ValueChanged<bool> onHideMuted;
  final ValueChanged<bool> onTrace;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onResetZoom;
  final ValueChanged<bool> onFingering;
  final ValueChanged<bool> onFingeringExplanation;
  final Future<void> Function(FingeringRequestModeEnum mode) onAskFingering;
  final Future<FingeringPasteEntity?> Function() onPasteFingering;
  final Future<void> Function() onRetryFingering;
  final VoidCallback onClearFingering;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([shellStore, songStore, sheetStore]),
      builder: (context, child) {
        final song = songStore.state;
        final sheet = sheetStore.state;

        return ShellDropPanelComponent(
          open: shellStore.sheetPanelOpen && song is PlayAlongStoreSuccessState,
          children: [
            if (song is PlayAlongStoreSuccessState) ...[
              SegmentedButton<SheetWidthEnum>(
                showSelectedIcon: false,
                style: const ButtonStyle(visualDensity: VisualDensity.compact),
                segments: [
                  ButtonSegment(
                    value: SheetWidthEnum.page,
                    icon: const Icon(Icons.description_outlined),
                    label: Text(context.l10n.page),
                  ),
                  ButtonSegment(
                    value: SheetWidthEnum.wide,
                    icon: const Icon(Icons.crop_landscape),
                    label: Text(context.l10n.wide),
                  ),
                  ButtonSegment(
                    value: SheetWidthEnum.expand,
                    icon: const Icon(Icons.open_in_full),
                    label: Text(context.l10n.expand),
                  ),
                ],
                selected: {shellStore.view.sheetWidth},
                onSelectionChanged: (s) => onSheetWidth(s.first),
              ),
              PlayAlongViewOptionsComponent(
                view: sheet,
                onShowHands: onShowHands,
                onNoteNames: onNoteNames,
                onHorizontal: onHorizontal,
                onFollow: onFollow,
                onHideMuted: onHideMuted,
                onTrace: onTrace,
                onZoomIn: onZoomIn,
                onZoomOut: onZoomOut,
                onResetZoom: onResetZoom,
              ),
              PlayAlongFingeringComponent(
                shown: sheet.fingering,
                hasFingering: song.hasFingering,
                explain: sheet.fingeringExplanation,
                onShown: onFingering,
                onExplain: onFingeringExplanation,
                onAsk: onAskFingering,
                onPaste: onPasteFingering,
                onRetry: onRetryFingering,
                onClear: onClearFingering,
              ),
            ],
          ],
        );
      },
    );
  }
}
