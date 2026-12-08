import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';

// A panel beside what is played, on either side, that stays open while
// playing: a title, a close button and its sections.
class PracticeSidePanelComponent extends StatelessWidget {
  const PracticeSidePanelComponent({
    super.key,
    required this.open,
    required this.left,
    required this.title,
    required this.closeTooltip,
    required this.onClose,
    required this.children,
  });

  static const width = 400.0;

  final bool open;
  final bool left;
  final String title;
  final String closeTooltip;
  final VoidCallback onClose;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final border = BorderSide(color: context.colorScheme.outlineVariant);
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      alignment: left ? Alignment.centerRight : Alignment.centerLeft,
      child: !open
          ? const SizedBox(height: double.infinity)
          : SizedBox(
              width: width,
              child: Material(
                color: context.colorScheme.surfaceContainerLow,
                shape: left ? Border(right: border) : Border(left: border),
                // Not a lazy list: measuring sections as they scroll in moves
                // the offset, which shuts any menu open in the panel.
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.titleLarge,
                              ),
                            ),
                            IconButton(
                              tooltip: closeTooltip,
                              onPressed: onClose,
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                      ),
                      ...children,
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
