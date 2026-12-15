import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sound/sound_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/failure_extensions.dart';
import '../controllers/sound_font_preview_store.dart';
import 'sound_failure_component.dart';
import 'sound_font_preview_header_component.dart';
import 'sound_font_preview_loading_component.dart';
import 'sound_font_preview_sounds_component.dart';

/// A SoundFont before it is added: its name, size and sounds.
class SoundFontPreviewDialogComponent extends StatelessWidget {
  const SoundFontPreviewDialogComponent({
    super.key,
    required this.store,
    required this.onStartHearing,
    required this.onStopHearing,
    required this.onAdd,
    required this.onClose,
    this.bytesInAMegabyte = 1024 * 1024,
  });

  final SoundFontPreviewStore store;
  final ValueChanged<SoundEntity> onStartHearing;
  final VoidCallback onStopHearing;
  final VoidCallback onAdd;
  final VoidCallback onClose;
  final int bytesInAMegabyte;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final hint = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 640),
        child: ListenableBuilder(
          listenable: store,
          builder: (context, child) {
            final state = store.state;

            final soundFont = store.soundFont;

            final details = switch (state) {
              SoundFontPreviewStoreSuccessState(:final preview) => [
                l10n.x_sounds(preview.sounds.length),
                l10n.x_mb(
                  (preview.sizeInBytes / bytesInAMegabyte).toStringAsFixed(1),
                ),
              ].join(' · '),
              _ => null,
            };

            final hearingFailure = switch (state) {
              SoundFontPreviewStoreSuccessState(:final failure) => failure,
              _ => null,
            };

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SoundFontPreviewHeaderComponent(
                  name: soundFont?.name ?? '',
                  path: soundFont?.path ?? '',
                  details: details,
                ),
                const Divider(height: 1),
                Flexible(
                  child: switch (state) {
                    SoundFontPreviewStoreInitialState() =>
                      const SizedBox.shrink(),
                    SoundFontPreviewStoreLoadingState() => const Padding(
                      padding: EdgeInsets.all(48),
                      child: SoundFontPreviewLoadingComponent(),
                    ),
                    SoundFontPreviewStoreFailureState(:final failure) =>
                      SoundFailureComponent(failure: failure),
                    SoundFontPreviewStoreSuccessState(:final preview) =>
                      SoundFontPreviewSoundsComponent(
                        sounds: preview.sounds,
                        hearing: store.hearing,
                        onStartHearing: onStartHearing,
                        onStopHearing: onStopHearing,
                      ),
                  },
                ),
                if (hearingFailure != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                    child: Text(
                      hearingFailure.message(context),
                      style: hint?.copyWith(color: context.colorScheme.error),
                    ),
                  ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: 8,
                    children: [
                      TextButton(onPressed: onClose, child: Text(l10n.cancel)),
                      FilledButton.icon(
                        onPressed: state is SoundFontPreviewStoreSuccessState
                            ? onAdd
                            : null,
                        icon: const Icon(Icons.add),
                        label: Text(l10n.add_and_use),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
