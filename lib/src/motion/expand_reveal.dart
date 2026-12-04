import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// Shows or hides a section by growing its height and fading it in (advanced filters, details).
///
/// Opening uses [AppMotion.medium] with the strong ease-out; closing is faster
/// ([AppMotion.exit]) and softer. When fully closed the child leaves the tree, so hidden fields
/// cannot take focus or be read by screen readers. Under reduce motion it opens and closes at once.
class ExpandReveal extends StatefulWidget {
  const ExpandReveal({super.key, required this.expanded, required this.child});

  final bool expanded;
  final Widget child;

  @override
  State<ExpandReveal> createState() => _ExpandRevealState();
}

class _ExpandRevealState extends State<ExpandReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: widget.expanded ? 1 : 0,
  )..addStatusListener(_onStatus);
  CurvedAnimation? _curve;

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.motion;
    _controller
      ..duration = context.duration((m) => m.medium)
      ..reverseDuration = context.duration((m) => m.exit);
    _curve ??= CurvedAnimation(
      parent: _controller,
      curve: motion.emphasized,
      reverseCurve: motion.exitCurve,
    );
  }

  @override
  void didUpdateWidget(ExpandReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.expanded == oldWidget.expanded) return;
    if (widget.expanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _curve?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.expanded && _controller.isDismissed) {
      return const SizedBox.shrink();
    }
    final curve = _curve!;
    return SizeTransition(
      sizeFactor: curve,
      axisAlignment: -1,
      child: FadeTransition(opacity: curve, child: widget.child),
    );
  }
}
