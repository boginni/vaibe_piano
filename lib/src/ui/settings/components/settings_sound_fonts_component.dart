import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sound/sound_font_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/failure_extensions.dart';
import '../../sound/controllers/sound_store.dart';
import 'settings_section_component.dart';

/// The synth piano, always ticked, and at most one SoundFont beside it. The
/// place of the progress bar is always kept, so that nothing moves.
class SettingsSoundFontsComponent extends StatelessWidget {
  const SettingsSoundFontsComponent({
    super.key,
    required this.store,
    required this.onUse,
    required this.onLetGo,
    required this.onChoose,
  });

  final SoundStore store;
  final ValueChanged<SoundFontEntity> onUse;
  final VoidCallback onLetGo;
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
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: true,
                onChanged: null,
                title: Text(l10n.built_in_synth_piano),
                subtitle: Text(l10n.always_there_beside_the_soundfont_ticked),
              ),
              for (final soundFont
                  in ready?.soundFonts ?? const <SoundFontEntity>[])
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: soundFont == ready?.openSoundFont,
                  onChanged: store.openingSoundFont
                      ? null
                      : (ticked) => ticked ?? false
                            ? onUse(soundFont)
                            : onLetGo(),
                  title: Text(soundFont.name),
                  subtitle: Text(
                    soundFont.path,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
                  icon: const Icon(Icons.add),
                  label: Text(l10n.add_a_soundfont),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
