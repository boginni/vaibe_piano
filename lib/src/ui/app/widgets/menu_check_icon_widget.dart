import 'package:flutter/material.dart';

class MenuCheckIconWidget extends StatelessWidget {
  const MenuCheckIconWidget({super.key, required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.check,
      size: 18,
      color: visible ? null : Colors.transparent,
    );
  }
}
