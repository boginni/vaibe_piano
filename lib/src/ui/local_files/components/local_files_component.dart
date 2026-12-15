import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/local_files/local_folder_enum.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/failure_extensions.dart';
import '../controllers/local_files_store.dart';
import 'records/local_folder_texts_record.dart';

class LocalFilesComponent extends StatelessWidget {
  const LocalFilesComponent({
    super.key,
    required this.store,
    required this.onOpen,
  });

  final LocalFilesStore store;
  final ValueChanged<LocalFolderEnum> onOpen;

  static LocalFolderTextsRecord _folderTexts(
    BuildContext context,
    LocalFolderEnum folder,
  ) {
    final l10n = context.l10n;

    return switch (folder) {
      LocalFolderEnum.data => LocalFolderTextsRecord(
        icon: Icons.folder_outlined,
        title: l10n.saved_data,
        explanation: l10n.your_settings_scores_fingerings_and_presets,
      ),
      LocalFolderEnum.soundFonts => LocalFolderTextsRecord(
        icon: Icons.library_music_outlined,
        title: l10n.soundfonts,
        explanation: l10n
            .each_soundfont_you_choose_is_copied_here_so_the_original_can_go,
      ),
      LocalFolderEnum.exports => LocalFolderTextsRecord(
        icon: Icons.description_outlined,
        title: l10n.exports,
        explanation: l10n.what_you_played_exported_as_text,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final hint = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final failure = store.failure;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(l10n.what_the_app_keeps_on_this_computer, style: hint),
            if (store.folders.isEmpty && failure == null)
              Text(
                l10n.only_the_app_on_a_computer_has_folders_to_open,
                style: hint,
              ),
            for (final MapEntry(key: folder, value: path)
                in store.folders.entries)
              if (_folderTexts(context, folder) case final texts)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  isThreeLine: true,
                  leading: Icon(texts.icon),
                  title: Text(texts.title),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(texts.explanation),
                      Text(path, style: hint),
                    ],
                  ),
                  trailing: OutlinedButton.icon(
                    onPressed: () => onOpen(folder),
                    icon: const Icon(Icons.folder_open, size: 18),
                    label: Text(l10n.open_the_folder),
                  ),
                ),
            if (failure != null)
              Text(
                failure.message(context),
                style: hint?.copyWith(color: context.colorScheme.error),
              ),
          ],
        );
      },
    );
  }
}
