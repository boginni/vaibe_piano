import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sound/sound_font_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/failure_extensions.dart';
import '../../sound/controllers/sound_store.dart';
import 'settings_section_component.dart';

/// The place of the progress bar is always kept, so that nothing moves.
class SettingsSoundFontsComponent extends StatelessWidget {
  const SettingsSoundFontsComponent({
    super.key,
    required this.store,
    required this.onUse,
    required this.onChoose,
  });

  final SoundStore store;
  final ValueChanged<SoundFontEntity> onUse;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final hint = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );

    return SettingsSectionComponent(
      title: l10n.soundfont_files,
      child: ListenableBuilder(
        listenable: store,
        builder: (context, child) {
          final state = store.state;

          final ready = state is SoundStoreSuccessState ? state : null;
          final failure = ready?.failure;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.a_soundfont_holds_the_instruments_you_can_pick,
                style: hint,
              ),
              const SizedBox(height: 8),

              SizedBox(
                height: 4,
                child: store.openingSoundFont
                    ? const LinearProgressIndicator()
                    : null,
              ),
              if (ready != null &&
                  ready.openSoundFont == null &&
                  ready.soundFonts.isNotEmpty)
                Text(
                  l10n.the_soundfont_isnt_loaded_only_the_synth_piano_is_there,
                ),
              RadioGroup<SoundFontEntity>(
                groupValue: ready?.openSoundFont,
                onChanged: (soundFont) {
                  if (soundFont != null && !store.openingSoundFont) {
                    onUse(soundFont);
                  }
                },
                child: Column(
                  children: [
                    for (final soundFont
                        in ready?.soundFonts ?? const <SoundFontEntity>[])
                      RadioListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        value: soundFont,
                        title: Text(soundFont.name),
                        subtitle: Text(
                          soundFont.path,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
              if (failure != null)
                Text(
                  failure.message(context),
                  style: hint?.copyWith(color: context.colorScheme.error),
                ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: ready == null || store.openingSoundFont
                      ? null
                      : onChoose,
                  icon: const Icon(Icons.folder_open),
                  label: Text(l10n.choose_a_soundfont),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
