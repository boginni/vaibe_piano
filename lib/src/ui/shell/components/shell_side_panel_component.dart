import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';

class ShellSidePanelComponent extends StatelessWidget {
  const ShellSidePanelComponent({
    super.key,
    required this.open,
    required this.left,
    required this.title,
    required this.closeTooltip,
    required this.onClose,
    required this.children,
    this.width = 400,
  });

  final double width;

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
