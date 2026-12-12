import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/theme_context.dart';

/// Default wait: a load faster than this never shows a spinner at all.
const Duration _defaultWait = Duration(milliseconds: 300);

/// Shows its child only after [wait], with a quick fade: a loading indicator that never flashes.
///
/// Wrap the spinner or the "Carregando..." text of something that is usually fast: a quick load shows
/// nothing, a slow one shows the indicator calmly. The fade takes [AppMotion.fast]. Under reduce motion it
/// still waits, then shows at once.
class DelayedReveal extends StatefulWidget {
  const DelayedReveal({
    super.key,
    required this.child,
    this.wait = _defaultWait,
  });

  final Widget child;
  final Duration wait;

  @override
  State<DelayedReveal> createState() => _DelayedRevealState();
}

class _DelayedRevealState extends State<DelayedReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void initState() {
    super.initState();
    // Created up front: creating it lazily in dispose would look up the context after it is gone.
    _controller;
  }

  CurvedAnimation? _opacity;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final fade = context.reduceMotion ? Duration.zero : context.motion.fast;
    final total = widget.wait + fade;
    if (total == Duration.zero) {
      _controller.value = 1;
      return;
    }
    final start = widget.wait.inMicroseconds / total.inMicroseconds;
    _controller.duration = total;
    _opacity = CurvedAnimation(
      parent: _controller,
      // Under reduce motion start == 1: a step, no fade.
      curve: start >= 1 ? const Threshold(1) : Interval(start, 1),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _opacity?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final opacity = _opacity;
    if (opacity == null) return widget.child;
    return FadeTransition(opacity: opacity, child: widget.child);
  }
}
