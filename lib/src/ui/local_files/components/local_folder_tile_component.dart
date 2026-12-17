import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import 'records/local_folder_texts_record.dart';

class LocalFolderTileComponent extends StatelessWidget {
  const LocalFolderTileComponent({
    super.key,
    required this.texts,
    required this.path,
    required this.hint,
    required this.onOpen,
  });

  final LocalFolderTextsRecord texts;
  final String path;
  final TextStyle? hint;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return ListTile(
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
        onPressed: onOpen,
        icon: const Icon(Icons.folder_open, size: 18),
        label: Text(context.l10n.open_the_folder),
      ),
    );
  }
}
