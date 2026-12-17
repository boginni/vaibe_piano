import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/dto/entities/sound/sound_control_enum.dart';

extension SoundControlL10n on SoundControlEnum {
  String label(BuildContext context, double controlValue) => switch (this) {
    .volume => context.l10n.volume_x(
      (SoundControlEnum.volumeGain(controlValue) * 100).round(),
    ),
    .velocity => context.l10n.x_y_percent(
      context.l10n.velocity,
      (controlValue * 100).round(),
    ),
    .cutoff => context.l10n.cutoff,
    .resonance => context.l10n.x_y_percent(
      context.l10n.resonance,
      (controlValue * 100).round(),
    ),
    .attack => context.l10n.attack,
    .release => context.l10n.x_y_percent(
      context.l10n.release,
      (controlValue * 100).round(),
    ),
    .chorus => context.l10n.chorus,
    .delay => context.l10n.delay,
    .reverb => context.l10n.x_y_percent(
      context.l10n.reverb,
      (controlValue * 100).round(),
    ),
    .modulation => context.l10n.modulation,
  };

  String explanation(BuildContext context) => switch (this) {
    .volume => context.l10n.how_loud_it_plays_past_the_middle_it_is_boosted,
    .velocity =>
      context
          .l10n
          .how_much_a_harder_touch_sounds_louder_0_every_note_alike_as_on_an_organ,
    .cutoff => context.l10n.brightness_lower_it_to_soften_the_high_overtones,
    .resonance => context.l10n.rings_at_the_cutoff_high_values_whistle,
    .attack => context.l10n.how_slowly_each_note_fades_in,
    .release =>
      context
          .l10n
          .how_long_each_note_lingers_once_let_go_100_as_the_sound_has_it,
    .chorus => context.l10n.thickens_the_sound_as_several_players_would,
    .delay => context.l10n.echoes_that_repeat_each_note,
    .reverb => context.l10n.the_room_from_dry_to_a_large_hall,
    .modulation => context.l10n.vibrato_as_a_keyboards_modulation_wheel,
  };
}
