import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/theme_context.dart';

/// How far below its place an item starts, as a share of its own height: it rises, it does not fly.
const double _riseShare = 0.08;

/// Fade + slight rise for list items, in cascade, only for the first visible items of the first load.
///
/// Inside a [StaggerScope] (which `AppListView` and `AppGridView` already add) nothing else is needed:
/// only the items built in the first frame that has items get the entrance, so items that scroll in
/// later, a refresh, a filter change or a row recreated by a lazy list never replay it. Without a scope
/// the decision is taken once per item from [enabled].
///
/// Built for long lists: at most [AppMotion.staggerLimit] items animate, each with its own short
/// controller, and only opacity and translation change (`FadeTransition` + `SlideTransition`, no layout,
/// no rebuild per frame). Under reduce motion the item is shown in place at once.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
    this.enabled = true,
  });

  /// Position in the list: sets the delay and whether it is within [AppMotion.staggerLimit].
  final int index;

  /// False skips the entrance. Inside a [StaggerScope] the scope already decides; leave it true.
  final bool enabled;
  final Widget child;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  CurvedAnimation? _progress;
  Animation<Offset>? _rise;
  bool _decided = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_decided) return;
    _decided = true;
    final motion = context.motion;
    final scope = StaggerScope._of(context);
    final inWindow = scope?.claim() ?? true;
    final animate = widget.enabled &&
        inWindow &&
        !context.reduceMotion &&
        widget.index < motion.staggerLimit;
    if (!animate) return;
    final delay = motion.staggerInterval * widget.index;
    final total = delay + motion.slow;
    // The delay lives inside the same controller (no Timer): nothing to cancel, nothing pending.
    final controller = AnimationController(vsync: this, duration: total);
    final progress = CurvedAnimation(
      parent: controller,
      curve: Interval(
        delay.inMicroseconds / total.inMicroseconds,
        1,
        curve: motion.enter,
      ),
    );
    _controller = controller;
    _progress = progress;
    _rise = Tween(begin: const Offset(0, _riseShare), end: Offset.zero)
        .animate(progress);
    controller.forward();
  }

  @override
  void dispose() {
    _progress?.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    final rise = _rise;
    if (progress == null || rise == null) return widget.child;
    return FadeTransition(
      opacity: progress,
      child: SlideTransition(position: rise, child: widget.child),
    );
  }
}

/// Remembers, for one list, that its cascade already played: only the items built in the first frame
/// that has items enter; every item built after that frame shows in place.
///
/// `AppListView` and `AppGridView` add it. Use it directly around a `CustomScrollView` or a `Column`
/// whose items are wrapped in [StaggeredEntrance]. Lives as long as the list: opening the screen again
/// plays the cascade again.
///
/// Changing [replay] to a new non-null value opens the entrance again for the items created in that frame
/// (a page appended to the list); items that already exist never replay.
class StaggerScope extends StatefulWidget {
  const StaggerScope({super.key, required this.child, this.replay});

  final Widget child;

  /// A new non-null value reopens the entrance for one frame. Null (or the same value) changes nothing.
  final Object? replay;

  static _StaggerScopeState? _of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_StaggerScopeMarker>()?.state;

  @override
  State<StaggerScope> createState() => _StaggerScopeState();
}

class _StaggerScopeState extends State<StaggerScope> {
  /// Null until the first item asks; true during that frame; false for good afterwards.
  bool? _open;

  /// Whether an item built now belongs to the entrance. The first call opens the window and closes it
  /// at the end of the frame.
  bool claim() {
    final open = _open;
    if (open != null) return open;
    _openForThisFrame();
    return true;
  }

  void _openForThisFrame() {
    _open = true;
    SchedulerBinding.instance.addPostFrameCallback((_) => _open = false);
  }

  @override
  void didUpdateWidget(StaggerScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reopened during the build of this frame: only the items created while it builds enter.
    if (widget.replay != null && widget.replay != oldWidget.replay) {
      _openForThisFrame();
    }
  }

  @override
  Widget build(BuildContext context) =>
      _StaggerScopeMarker(state: this, child: widget.child);
}

class _StaggerScopeMarker extends InheritedWidget {
  const _StaggerScopeMarker({required this.state, required super.child});

  final _StaggerScopeState state;

  @override
  bool updateShouldNotify(_StaggerScopeMarker oldWidget) => false;
}
