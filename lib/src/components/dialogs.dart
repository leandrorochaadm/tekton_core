import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/theme_context.dart';

/// Same opacity as the Material barrier.
const double _barrierOpacity = 0.54;

/// The dialog grows from this scale to 1 (it never grows from zero).
const double _dialogScaleBegin = 0.9;

/// Opens a dialog that fades in and springs up (the overshoot of [AppMotion.pressRelease]) and
/// leaves faster than it came.
///
/// The same route runs on iOS and Android. Under reduce motion the dialog is ready on the first
/// frame. Returns what was passed to `Navigator.pop`, or `null` when closed by the barrier.
Future<T?> showAppDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  return navigator.push<T>(
    _AppDialogRoute<T>(
      context: context,
      builder: builder,
      barrierDismissible: barrierDismissible,
      barrierColor: DialogTheme.of(context).barrierColor ?? context.colors.scrim.withValues(alpha: _barrierOpacity),
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      openDuration: context.duration((m) => m.slow),
      closeDuration: context.duration((m) => m.exit),
      motion: context.motion,
      reduceMotion: context.reduceMotion,
    ),
  );
}

class _AppDialogRoute<T> extends DialogRoute<T> {
  _AppDialogRoute({
    required super.context,
    required super.builder,
    required super.barrierDismissible,
    required Color super.barrierColor,
    required String super.barrierLabel,
    required CapturedThemes super.themes,
    required Duration openDuration,
    required Duration closeDuration,
    required AppMotion motion,
    required bool reduceMotion,
  })  : _openDuration = openDuration,
        _closeDuration = closeDuration,
        _motion = motion,
        _reduceMotion = reduceMotion;

  final Duration _openDuration;
  final Duration _closeDuration;
  final AppMotion _motion;
  final bool _reduceMotion;

  CurvedAnimation? _fade;
  CurvedAnimation? _scale;

  @override
  Duration get transitionDuration => _openDuration;

  @override
  Duration get reverseTransitionDuration => _closeDuration;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (_reduceMotion) return child;
    if (_fade?.parent != animation) {
      _fade?.dispose();
      _scale?.dispose();
      _fade = CurvedAnimation(
        parent: animation,
        curve: _motion.enter,
        reverseCurve: _motion.exitCurve,
      );
      _scale = CurvedAnimation(
        parent: animation,
        curve: _motion.pressRelease,
        reverseCurve: _motion.exitCurve,
      );
    }
    return FadeTransition(
      opacity: _fade!,
      child: ScaleTransition(
        scale: Tween<double>(begin: _dialogScaleBegin, end: 1).animate(_scale!),
        child: child,
      ),
    );
  }

  @override
  void dispose() {
    _fade?.dispose();
    _scale?.dispose();
    super.dispose();
  }
}
