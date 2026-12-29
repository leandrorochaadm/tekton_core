import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// Rebuilds [child] from scratch when reduce motion is turned on while the chart is on screen.
///
/// Some effects only read the option when they start (a count, an implicit tween, a cascade entrance, a swap),
/// so one already running would play to its end. A new subtree starts in the final state. Turning the option
/// off keeps the subtree, so nothing replays.
class ChartMotionReset extends StatefulWidget {
  const ChartMotionReset({super.key, required this.child});

  final Widget child;

  @override
  State<ChartMotionReset> createState() => _ChartMotionResetState();
}

class _ChartMotionResetState extends State<ChartMotionReset> {
  bool? _reduced;
  int _generation = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = context.reduceMotion;
    if (reduced && _reduced == false) _generation++;
    _reduced = reduced;
  }

  @override
  Widget build(BuildContext context) => KeyedSubtree(key: ValueKey(_generation), child: widget.child);
}
