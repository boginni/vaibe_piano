import 'package:flutter/material.dart';

class ShellDropPanelComponent extends StatelessWidget {
  const ShellDropPanelComponent({
    super.key,
    required this.open,
    required this.children,
  });

  final bool open;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      alignment: Alignment.topCenter,
      child: !open
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Align(
                alignment: Alignment.topLeft,
                child: Wrap(
                  spacing: 24,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: children,
                ),
              ),
            ),
    );
  }
}
