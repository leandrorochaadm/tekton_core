import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/theme_context.dart';

/// A fade + rise entrance for a title, a hero value or each section of a screen.
///
/// Runs once when inserted, after [delay], with the strong ease-out of [AppMotion.enter]. Wrap every
/// section so the screen builds up as it opens and as the user scrolls to each part. Inside a lazy
/// list (`ListView.builder`, slivers) a section is rebuilt each time it scrolls back in: give it an
/// [id] and it animates only the first time on that screen. Lists of items use `StaggeredEntrance`.
/// Under reduce motion the child is shown in place at once.
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offsetY = 12,
    this.duration,
    this.id,
  });

  final Widget child;

  /// Unique on the screen. When set, the entrance plays once per screen visit: the section that
  /// scrolls out and back in (and is rebuilt) shows in place. Remembered in the route's
  /// [PageStorage], so it resets when the screen is opened again.
  final Object? id;

  /// Wait before starting (to follow another element), part of the same single animation.
  final Duration delay;

  /// How far below its place the child starts, in logical pixels. Small: it rises, it does not fly.
  final double offsetY;

  /// Defaults to [AppMotion.medium].
  final Duration? duration;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _progress;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final motion = context.motion;
    if (context.reduceMotion || _seenBefore()) {
      _progress = const AlwaysStoppedAnimation(1);
      return;
    }
    final run = widget.duration ?? motion.medium;
    final total = widget.delay + run;
    // The delay lives inside the same controller (no Timer): nothing to cancel, nothing pending.
    final start = total == Duration.zero
        ? 0.0
        : widget.delay.inMicroseconds / total.inMicroseconds;
    _controller.duration = total;
    _progress = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, 1, curve: motion.enter),
    );
    _controller.forward();
  }

  /// True when this [Reveal.id] already played on this screen; marks it as played otherwise.
  bool _seenBefore() {
    final id = widget.id;
    if (id == null) return false;
    final storage = PageStorage.maybeOf(context);
    if (storage == null) return false;
    final key = _RevealSeenKey(id);
    if (storage.readState(context, identifier: key) == true) return true;
    storage.writeState(context, true, identifier: key);
    return false;
  }

  @override
  void dispose() {
    final progress = _progress;
    if (progress is CurvedAnimation) progress.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // FadeTransition animates the opacity layer directly; Opacity inside a builder rebuilds it every frame.
    return FadeTransition(
      opacity: _progress,
      child: AnimatedBuilder(
        animation: _progress,
        child: widget.child,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, widget.offsetY * (1 - _progress.value)),
          child: child,
        ),
      ),
    );
  }
}

/// PageStorage identifier for a played [Reveal]: wraps the id so it never collides with scroll offsets.
@immutable
class _RevealSeenKey {
  const _RevealSeenKey(this.id);

  final Object id;

  @override
  bool operator ==(Object other) => other is _RevealSeenKey && other.id == id;

  @override
  int get hashCode => Object.hash(_RevealSeenKey, id);
}
