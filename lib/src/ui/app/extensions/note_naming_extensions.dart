import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/dto/entities/settings/note_naming_enum.dart';

extension NoteNamingExtensions on NoteNamingEnum {
  List<String> noteNames(BuildContext context) => switch (this) {
    NoteNamingEnum.letters => context.l10n.c_d_e_f_g_a_b.split(','),
    NoteNamingEnum.solfege => context.l10n.do_re_mi_fa_sol_la_si.split(','),
  };
}
