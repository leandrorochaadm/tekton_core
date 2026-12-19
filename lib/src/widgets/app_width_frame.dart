import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import '../theme/tokens.dart';

/// Keeps the app at phone/tablet proportion on wide screens (desktop browser).
///
/// Use it **once per app**, in `MaterialApp.builder`, around the router child. Every screen, dialog and
/// bottom sheet then stays inside the column, so no screen deals with width on its own:
///
/// ```dart
/// MaterialApp.router(
///   routerConfig: router,
///   builder: (context, child) => AppWidthFrame(child: child!),
/// )
/// ```
///
/// A nested `MaterialApp` or a separate `Overlay` is outside the frame. By default it only acts on the web
/// ([enabled] is [kIsWeb]); native phones and tablets are never framed. Up to [maxWidth] it does
/// nothing visible. Above it, the app is centered in a column of [maxWidth] with a soft shadow, over a
/// horizontal gradient: light right next to the column, darkening toward the screen edges, so the eye
/// stays on the app. Colors come from the theme (no fixed colors, so it stays white label), with
/// lighter tones in a dark theme.
///
/// The gradient is static (nothing animates), so the app can go idle. The widget tree has the same shape
/// in every case, so the app keeps its state (routes, typed text) when the window crosses [maxWidth].
/// Dialogs and bottom sheets dim only the column, because they live inside the app's overlay.
class AppWidthFrame extends StatelessWidget {
  const AppWidthFrame({
    super.key,
    required this.child,
    this.maxWidth = AppSizes.appMaxWidth,
    this.enabled = kIsWeb,
  });

  final Widget child;

  /// Widest the app gets.
  final double maxWidth;

  /// Turns the frame on. Defaults to web only.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final wide = enabled && media.size.width > maxWidth;
    final colors = context.colors;
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: wide
              ? DecoratedBox(decoration: BoxDecoration(gradient: _gradient(colors, media.size.width)))
              : const SizedBox.shrink(),
        ),
        Align(
          child: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: wide
                  ? [
                      BoxShadow(
                        color: colors.shadow.withValues(alpha: AppSizes.frameShadowAlpha),
                        blurRadius: AppSizes.frameShadowBlur,
                        spreadRadius: AppSizes.frameShadowSpread,
                      ),
                    ]
                  : const [],
            ),
            child: ClipRect(
              child: SizedBox(
                width: wide ? maxWidth : double.infinity,
                height: double.infinity,
                child: MediaQuery(
                  data: media.copyWith(size: Size(wide ? maxWidth : media.size.width, media.size.height)),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Light next to the column, dark at the screen edges. Same on both sides.
  LinearGradient _gradient(ColorScheme colors, double width) {
    final isDark = colors.brightness == Brightness.dark;
    final light = Color.lerp(colors.surface, colors.primary, isDark ? 0.35 : 0.22)!;
    final dark = isDark ? colors.scrim : Color.lerp(colors.scrim, colors.primary, 0.55)!;
    final columnStart = (width - maxWidth) / 2 / width;
    return LinearGradient(
      colors: [dark, light, light, dark],
      stops: [0, columnStart, 1 - columnStart, 1],
    );
  }
}
