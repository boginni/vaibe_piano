import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class PlayAlongClockComponent extends StatefulWidget {
  const PlayAlongClockComponent({
    super.key,
    required this.onAdvance,
    required this.child,
  });

  final ValueChanged<Duration> onAdvance;
  final Widget child;

  @override
  State<PlayAlongClockComponent> createState() =>
      _PlayAlongClockComponentState();
}

class _PlayAlongClockComponentState extends State<PlayAlongClockComponent>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _last = ValueNotifier(Duration.zero);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    widget.onAdvance(elapsed - _last.value);
    _last.value = elapsed;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _last.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
