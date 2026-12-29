import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../motion/app_haptic.dart';

/// Finds the item under a point of the chart (local coordinates), or `null` for none.
typedef ChartHitTest = int? Function(Offset position);

/// Tap and drag handling shared by the charts.
///
/// - a tap on an item highlights it; a tap on the highlighted item, or outside every item, clears it;
/// - dragging the finger sideways moves the highlight to the item under it (only the horizontal drag is
///   claimed, so the screen around the chart keeps scrolling when the finger starts on it);
/// - every new highlighted item plays [AppHaptic.selection], also under reduce motion (the vibration does not
///   move the screen).
class ChartTouch extends StatefulWidget {
  const ChartTouch({
    super.key,
    required this.selected,
    required this.hitTest,
    required this.onChanged,
    required this.child,
  });

  final int? selected;
  final ChartHitTest hitTest;
  final ValueChanged<int?> onChanged;
  final Widget child;

  @override
  State<ChartTouch> createState() => _ChartTouchState();
}

class _ChartTouchState extends State<ChartTouch> {
  /// Last highlight reported, updated at once: several drag events can arrive before the chart rebuilds with
  /// the new [ChartTouch.selected], and each one must not vibrate and report the same item again.
  late int? _last = widget.selected;

  @override
  void didUpdateWidget(ChartTouch old) {
    super.didUpdateWidget(old);
    if (widget.selected != old.selected) _last = widget.selected;
  }

  void _set(int? index) {
    if (index == _last) return;
    _last = index;
    if (index != null) AppHaptic.selection.play();
    widget.onChanged(index);
  }

  void _tap(Offset position) {
    final hit = widget.hitTest(position);
    _set(hit == _last ? null : hit);
  }

  void _move(Offset position) {
    final hit = widget.hitTest(position);
    if (hit != null) _set(hit);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) => _tap(d.localPosition),
        onHorizontalDragStart: (d) => _move(d.localPosition),
        onHorizontalDragUpdate: (d) => _move(d.localPosition),
        dragStartBehavior: DragStartBehavior.down,
        child: widget.child,
      );
}
