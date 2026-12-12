import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/material.dart';

import '../components/tone.dart';
import '../theme/app_motion.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';
import 'app_haptic.dart';

/// A button that confirms only when held until it fills: for actions that cannot be undone.
///
/// Pressing starts filling it over [AppMotion.hold] (with a tap vibration); letting go early empties it
/// quickly and nothing happens; reaching the end vibrates with [AppHaptic.success] and calls [onConfirmed].
/// The fill is linear because it shows time. A screen reader user confirms with a double tap (holding is
/// hard there). Under reduce motion the fill still shows the time, and emptying is instant.
class HoldToConfirm extends StatefulWidget {
  const HoldToConfirm({
    super.key,
    required this.label,
    required this.onConfirmed,
    this.icon,
    this.tone = AppTone.danger,
  });

  /// Says what holding does ("Segure para apagar").
  final String label;
  final VoidCallback? onConfirmed;
  final IconData? icon;
  final AppTone tone;

  @override
  State<HoldToConfirm> createState() => _HoldToConfirmState();
}

class _HoldToConfirmState extends State<HoldToConfirm>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fill = AnimationController(vsync: this)
    ..addStatusListener(_onStatus);

  @override
  void initState() {
    super.initState();
    // Created up front: creating it lazily in dispose would look up the context after it is gone.
    _fill;
  }

  /// Where the finger went down; null once it moved too far (a scroll, not a hold).
  Offset? _origin;

  bool get _enabled => widget.onConfirmed != null;

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _confirm();
    _fill.value = 0;
  }

  void _confirm() {
    AppHaptic.success.play();
    widget.onConfirmed?.call();
  }

  void _start() {
    if (!_enabled) return;
    AppHaptic.tap.play();
    _fill.duration = context.motion.hold;
    _fill.forward();
  }

  void _cancel() {
    if (_fill.isCompleted) return;
    // Released before the first frame: just stop, there is nothing to empty.
    if (_fill.value == 0) {
      _fill.stop();
      return;
    }
    _fill.reverseDuration = context.duration((m) => m.fast);
    _fill.reverse();
  }

  // A finger that travels is scrolling the screen: holding while scrolling must never confirm.
  void _onPointerMove(PointerMoveEvent event) {
    final origin = _origin;
    if (origin == null || (event.position - origin).distance <= kTouchSlop) {
      return;
    }
    _origin = null;
    _cancel();
  }

  void _release() {
    _origin = null;
    _cancel();
  }

  @override
  void dispose() {
    _fill.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.tone(widget.tone);
    final textStyle =
        context.text.labelLarge?.copyWith(color: colors.onContainer);
    final icon = widget.icon;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: AppSizes.iconMedium, color: colors.onContainer),
          const SizedBox(width: AppSpacing.s8),
        ],
        Flexible(
          child: Text(
            widget.label,
            style: textStyle,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
    return Semantics(
      button: true,
      enabled: _enabled,
      onTap: _enabled ? _confirm : null,
      child: ExcludeSemantics(
        child: Listener(
          onPointerDown: (event) {
            _origin = event.position;
            _start();
          },
          onPointerMove: _onPointerMove,
          onPointerUp: (_) => _release(),
          onPointerCancel: (_) => _release(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.buttonMedium),
            child: Opacity(
              opacity: _enabled ? 1 : AppOpacity.veil,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(child: ColoredBox(color: colors.container)),
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: _fill,
                        builder: (context, _) => FractionallySizedBox(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: _fill.value,
                          child: ColoredBox(
                            color: colors.accent
                                .withValues(alpha: AppOpacity.veil),
                          ),
                        ),
                      ),
                    ),
                    Padding(padding: AppInsets.button, child: content),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
