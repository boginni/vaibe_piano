import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/local_files/local_folder_enum.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/failure_extensions.dart';
import '../controllers/local_files_store.dart';

class LocalFilesComponent extends StatelessWidget {
  const LocalFilesComponent({
    super.key,
    required this.store,
    required this.onOpen,
  });

  final LocalFilesStore store;
  final ValueChanged<LocalFolderEnum> onOpen;

  static (IconData, String, String) _about(
    BuildContext context,
    LocalFolderEnum folder,
  ) {
    final l10n = context.l10n;
    return switch (folder) {
      LocalFolderEnum.data => (
        Icons.folder_outlined,
        l10n.saved_data,
        l10n.your_settings_scores_fingerings_and_presets,
      ),
      LocalFolderEnum.soundFonts => (
        Icons.library_music_outlined,
        l10n.soundfonts,
        l10n.each_soundfont_you_choose_is_copied_here_so_the_original_can_go,
      ),
      LocalFolderEnum.exports => (
        Icons.description_outlined,
        l10n.exports,
        l10n.what_you_played_exported_as_text,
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
            for (final folder in LocalFolderEnum.values)
              if (_about(context, folder) case (
                final icon,
                final title,
                final explanation,
              ))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  isThreeLine: true,
                  leading: Icon(icon),
                  title: Text(title),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(explanation),
                      Text(store.folders[folder] ?? '', style: hint),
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
