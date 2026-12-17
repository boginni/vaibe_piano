import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/settings/language_enum.dart';

class SettingsLanguagePickerComponent extends StatelessWidget {
  const SettingsLanguagePickerComponent({
    super.key,
    required this.language,
    required this.onLanguage,
  });

  final LanguageEnum language;
  final ValueChanged<LanguageEnum> onLanguage;

  @override
  Widget build(BuildContext context) {
    final languageSegments = <ButtonSegment<LanguageEnum>>[];

    for (final spokenLanguage in LanguageEnum.values) {
      final nativeName = spokenLanguage.nativeName;

      if (nativeName != null) {
        languageSegments.add(
          ButtonSegment(value: spokenLanguage, label: Text(nativeName)),
        );
      }
    }

    return SegmentedButton<LanguageEnum>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: LanguageEnum.system,
          label: Text(context.l10n.as_the_system),
        ),
        ...languageSegments,
      ],
      selected: {language},
      onSelectionChanged: (selection) => onLanguage(selection.first),
    );
  }
}
