import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../shell/shell_route.dart';
import '../components/splash_greeting_component.dart';
import '../controllers/splash_controller.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.controller});

  final SplashController controller;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      init();
    });
  }

  /// A sound that didn't load is told by the shell, where another can be
  /// chosen.
  Future<void> init() async {
    try {
      await widget.controller.init();
    } finally {
      if (mounted) {
        context.goToRoute(ShellRoute());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.controller.store;

    return Scaffold(
      body: ListenableBuilder(
        listenable: store,
        builder: (context, child) {
          return switch (store.dayPart) {
            final dayPart? => SplashGreetingComponent(dayPart: dayPart),
            null => const SizedBox.shrink(),
          };
        },
      ),
    );
  }
}
