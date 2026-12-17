import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Ticks only while the blank sheet runs, so a sheet at rest asks for no
/// frames.
class BlankSheetClockComponent extends StatefulWidget {
  const BlankSheetClockComponent({
    super.key,
    required this.running,
    required this.onAdvance,
    required this.child,
  });

  final bool running;
  final ValueChanged<Duration> onAdvance;
  final Widget child;

  @override
  State<BlankSheetClockComponent> createState() =>
      _BlankSheetClockComponentState();
}

class _BlankSheetClockComponentState extends State<BlankSheetClockComponent>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _last = ValueNotifier(Duration.zero);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _followRunning();
  }

  @override
  void didUpdateWidget(BlankSheetClockComponent old) {
    super.didUpdateWidget(old);
    _followRunning();
  }

  void _followRunning() {
    if (widget.running && _ticker.isActive == false) {
      _last.value = Duration.zero;
      _ticker.start();
    } else if (widget.running == false && _ticker.isActive) {
      _ticker.stop();
    }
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
