import 'package:app_assets/app_assets.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';
import '../controllers/about_store.dart';

class AboutComponent extends StatelessWidget {
  const AboutComponent({
    super.key,
    required this.store,
    required this.onLicences,
  });

  final AboutStore store;
  final VoidCallback onLicences;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Row(
          spacing: 16,
          children: [
            Image.asset(
              AppAssetsImages.vaibePianoIconPng,
              width: 48,
              height: 48,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.vaibe_piano, style: context.textTheme.titleLarge),
                ListenableBuilder(
                  listenable: store,
                  builder: (context, child) {
                    return Text(
                      switch (store.info) {
                        final appInfo? => l10n.version_x(
                          appInfo.build.isEmpty
                              ? appInfo.version
                              : '${appInfo.version} (${appInfo.build})',
                        ),
                        null => '',
                      },
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        Text(l10n.a_piano_on_your_computer_to_play_practise_and_listen),
        OutlinedButton(
          onPressed: onLicences,
          child: Text(l10n.open_source_licences),
        ),
      ],
    );
  }
}
