import 'package:flutter/material.dart';

class LevelsLoadingComponent extends StatelessWidget {
  const LevelsLoadingComponent({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}
