import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

// Moves the play-along on every frame while a song is open, whichever way
// it is shown.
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
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    widget.onAdvance(elapsed - _last);
    _last = elapsed;
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
