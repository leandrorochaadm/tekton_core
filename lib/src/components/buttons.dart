import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../motion/app_haptic.dart';
import '../motion/icon_swap.dart';
import '../motion/press_scale.dart';
import '../motion/shake_on_error.dart';
import '../motion/success_check.dart';
import '../craft/app_shadows.dart';
import '../theme/app_highlight_theme.dart';
import '../theme/app_motion.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';
import '../widgets/large_text.dart';
import 'icons.dart';

/// An action that may be synchronous or return a [Future] (save, pay, delete).
typedef AppAsyncCallback = FutureOr<void> Function();

/// Visual weight of an [AppButton]: one [primary] per screen, [danger] only for destructive actions.
///
/// [dangerText] is the quiet destructive action: a text button in the error color, for a
/// destructive action that is not the point of the screen ("Apagar conta" at the bottom of the
/// settings). Its confirmation dialog then uses [danger].
///
/// [highlight] is the optional call to action that stands out: flat fill with a shine band sweeping
/// across it, a colored glow under it and a lift on hover. Its colors come from [AppHighlightTheme]
/// (derived from the [ColorScheme] when the theme has none); its measures from [AppHighlightStyle].
enum AppButtonVariant {
  primary,
  secondary,
  outline,
  text,
  danger,
  dangerText,
  highlight,
}

/// Height and type size of an [AppButton]. Every size keeps a 48 tap target.
enum AppButtonSize { small, medium, large }

/// How long the success check stays before the button goes back to its label.
///
/// Long enough to be read, short enough not to block the next action. A pause, not a motion, so
/// it is kept under reduce motion too.
const Duration _successHold = Duration(milliseconds: 1200);

/// The main button of the kit: six variants, three sizes, optional icons and async support.
///
/// When [label] changes ("Assinar por R$ 9,90" -> "Assinar por R$ 99,00"), the old label fades out
/// and the new one fades in, and the width follows; under reduce motion the swap is instant.
///
/// When [onPressed] returns a [Future], the button:
/// - shows an inline spinner over the (kept, invisible) label, so its width never jumps;
/// - is locked until the future ends (a second tap does nothing, the flag is reset in `finally`);
/// - with [showSuccess], morphs into a check (plus [successLabel], e.g. "Salvo") for a moment,
///   then calls [onSuccessDone];
/// - when the future throws, shakes once and hands the error to [onError] (reported to
///   [FlutterError] when [onError] is null: a failure is never swallowed).
///
/// Flows that return a result instead of throwing (`Either`, `Result`) pass their error state to
/// [errorTrigger]: each new non-null value shakes the button. The press squashes it like jelly (no
/// ripple; [press] or [AppMotion.buttonPress]). A null [onPressed] disables the button.
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.expand = false,
    this.showSuccess = false,
    this.successLabel,
    this.onSuccessDone,
    this.onError,
    this.errorTrigger,
    this.press,
    this.highlightStyle = const AppHighlightStyle(),
    this.loading = false,
  });

  /// Verb that says what happens ("Salvar", "Apagar"), no exclamation mark.
  final String label;
  final AppAsyncCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? leadingIcon;
  final IconData? trailingIcon;

  /// Fills the available width (the main action at the bottom of a form).
  final bool expand;

  /// After an async [onPressed] succeeds, shows a check for a moment.
  final bool showSuccess;

  /// Text beside the check, the same verb in the past ("Apagar" -> "Apagado").
  final String? successLabel;

  /// Called when the action is done: after the success check, or right after the future when
  /// [showSuccess] is false. Closing a dialog here lets the user see the check first.
  final VoidCallback? onSuccessDone;

  /// Receives the error thrown by an async [onPressed].
  final void Function(Object error, StackTrace stackTrace)? onError;

  /// External error state (an error enum, a message, an attempt counter): a new non-null value
  /// shakes the button.
  final Object? errorTrigger;

  /// How this button reacts to the press; null follows [AppMotion.buttonPress].
  final PressStyle? press;

  /// Measures and options of the [AppButtonVariant.highlight] variant; ignored by the others.
  final AppHighlightStyle highlightStyle;

  /// Externally controlled loading: shows the inline spinner over the (invisible, width-keeping) label
  /// and locks the button (no tap, no haptic) at full opacity, in every variant. Semantics report it
  /// as disabled. It never doubles the spinner of an async [onPressed] that is also running.
  final bool loading;

  @override
  State<AppButton> createState() => _AppButtonState();
}

enum _ButtonPhase { idle, busy, success }

class _AppButtonState extends State<AppButton> {
  _ButtonPhase _phase = _ButtonPhase.idle;
  int _failures = 0;
  Timer? _successTimer;

  @override
  void dispose() {
    _successTimer?.cancel();
    super.dispose();
  }

  Future<void> _handlePressed() async {
    if (_phase != _ButtonPhase.idle || widget.loading) return;
    final result = widget.onPressed?.call();
    if (result is! Future<void>) return;
    setState(() => _phase = _ButtonPhase.busy);
    var succeeded = false;
    try {
      await result;
      succeeded = true;
    } catch (error, stackTrace) {
      _reportError(error, stackTrace);
    } finally {
      if (mounted) {
        setState(() {
          _phase = succeeded && widget.showSuccess ? _ButtonPhase.success : _ButtonPhase.idle;
          if (!succeeded) _failures++;
        });
      }
    }
    if (!succeeded || !mounted) return;
    if (widget.showSuccess) {
      _successTimer = Timer(_successHold, _endSuccess);
    } else {
      widget.onSuccessDone?.call();
    }
  }

  void _endSuccess() {
    if (!mounted) return;
    setState(() => _phase = _ButtonPhase.idle);
    widget.onSuccessDone?.call();
  }

  void _reportError(Object error, StackTrace stackTrace) {
    final onError = widget.onError;
    if (onError != null) {
      onError(error, stackTrace);
      return;
    }
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'tekton_core',
        context: ErrorDescription('while running the action of an AppButton'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final spec = _ButtonSpec.of(context, widget.variant, widget.size, widget.highlightStyle);
    // Controlled loading shows the busy overlay, unless the success check is on screen.
    final phase = widget.loading && _phase == _ButtonPhase.idle ? _ButtonPhase.busy : _phase;
    final idle = phase == _ButtonPhase.idle;
    final enabled = widget.onPressed != null;
    final style = spec.style(context, locked: !idle);

    final labelText = Text.rich(
      key: ValueKey(widget.label),
      TextSpan(
        children: [
          if (widget.leadingIcon != null)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.s8),
                child: Icon(widget.leadingIcon, size: spec.iconSize),
              ),
            ),
          TextSpan(text: widget.label),
          if (widget.trailingIcon != null)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: AppSpacing.s8),
                child: Icon(widget.trailingIcon, size: spec.iconSize),
              ),
            ),
        ],
      ),
      textAlign: TextAlign.center,
    );

    // A new label cross-fades in place and the width follows it. The outgoing label is hidden
    // from screen readers so they never read both.
    final swapDuration = context.duration((m) => m.fast);
    final swapCurve = context.motion.swap;
    final switcher = AnimatedSwitcher(
      duration: swapDuration,
      switchInCurve: swapCurve,
      switchOutCurve: swapCurve,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.center,
        children: [
          for (final old in previous) ExcludeSemantics(child: old),
          if (current != null) current,
        ],
      ),
      child: labelText,
    );
    // AnimatedSize asserts with a zero duration, so under reduce motion the width just snaps.
    final Widget label = swapDuration == Duration.zero
        ? switcher
        : AnimatedSize(
            duration: swapDuration,
            curve: swapCurve,
            child: switcher,
          );

    final overlay = switch (phase) {
      _ButtonPhase.idle => const SizedBox.shrink(key: ValueKey(_ButtonPhase.idle)),
      _ButtonPhase.busy => Center(
          key: const ValueKey(_ButtonPhase.busy),
          child: SizedBox.square(
            dimension: spec.iconSize,
            child: CircularProgressIndicator.adaptive(
              strokeWidth: AppSizes.borderFocus,
              valueColor: AlwaysStoppedAnimation(spec.foreground),
            ),
          ),
        ),
      _ButtonPhase.success => Center(
          key: const ValueKey(_ButtonPhase.success),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.s8,
              children: [
                SuccessCheck(size: spec.iconSize, color: spec.foreground),
                if (widget.successLabel != null)
                  Text(
                    widget.successLabel!,
                    style: spec.textStyle.copyWith(color: spec.foreground),
                  ),
              ],
            ),
          ),
        ),
    };

    final semanticsValue = switch (phase) {
      _ButtonPhase.idle => null,
      _ButtonPhase.busy => 'Carregando',
      _ButtonPhase.success => widget.successLabel ?? 'Concluído',
    };
    final content = Semantics(
      value: semanticsValue,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedOpacity(
            opacity: idle ? 1 : 0,
            duration: context.duration((m) => m.fast),
            alwaysIncludeSemantics: true,
            child: label,
          ),
          Positioned.fill(
            child: ExcludeSemantics(child: IconSwap(child: overlay)),
          ),
        ],
      ),
    );
    final highlight = widget.variant == AppButtonVariant.highlight;
    Widget button = highlight
        ? _HighlightSurface(
            label: widget.label,
            style: widget.highlightStyle,
            spec: spec,
            onTap: enabled && idle ? _handlePressed : null,
            enabled: enabled || !idle,
            locked: !idle,
            semanticsValue: semanticsValue,
            child: content,
          )
        : TextButton(
            onPressed: enabled && idle ? _handlePressed : null,
            style: style,
            child: content,
          );
    if (widget.expand) {
      button = SizedBox(width: double.infinity, child: button);
    }
    final result = ShakeOnError(
      trigger: widget.errorTrigger,
      haptic: AppHaptic.error,
      child: ShakeOnError(
        trigger: _failures == 0 ? null : _failures,
        haptic: AppHaptic.error,
        child: PressScale(
          enabled: enabled && idle,
          style: widget.press ?? context.motion.buttonPress,
          child: button,
        ),
      ),
    );
    return highlight ? _HighlightLift(lift: widget.highlightStyle.lift, child: result) : result;
  }
}

/// Resolved colors, sizes and style of one variant and size.
class _ButtonSpec {
  const _ButtonSpec({
    required this.variant,
    required this.background,
    required this.foreground,
    required this.height,
    required this.padding,
    required this.iconSize,
    required this.textStyle,
  });

  factory _ButtonSpec.of(
    BuildContext context,
    AppButtonVariant variant,
    AppButtonSize size,
    AppHighlightStyle highlightStyle,
  ) {
    final c = context.colors;
    final text = context.text;
    final highlight = highlightStyle.resolveColors(context);
    final (Color background, Color foreground) = switch (variant) {
      AppButtonVariant.primary => (c.primary, c.onPrimary),
      AppButtonVariant.secondary => (
          c.secondaryContainer,
          c.onSecondaryContainer,
        ),
      AppButtonVariant.outline => (Colors.transparent, c.primary),
      AppButtonVariant.text => (Colors.transparent, c.primary),
      AppButtonVariant.danger => (c.error, c.onError),
      AppButtonVariant.dangerText => (Colors.transparent, c.error),
      AppButtonVariant.highlight => (highlight.base, highlight.onBase),
    };
    final (double height, EdgeInsets padding, double icon, TextStyle? style) = switch (size) {
      AppButtonSize.small => (
          AppSizes.buttonSmall,
          const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s8,
          ),
          AppSizes.iconSmall,
          text.labelMedium,
        ),
      AppButtonSize.medium => (
          AppSizes.buttonMedium,
          AppInsets.button,
          AppSizes.iconMedium,
          text.labelLarge,
        ),
      AppButtonSize.large => (
          AppSizes.buttonLarge,
          const EdgeInsets.symmetric(
            horizontal: AppSpacing.s32,
            vertical: AppSpacing.s16,
          ),
          AppSizes.iconLarge,
          text.titleMedium,
        ),
    };
    return _ButtonSpec(
      variant: variant,
      background: background,
      foreground: foreground,
      height: height,
      padding: padding,
      iconSize: icon,
      // Emphasis weight comes from the theme (titleSmall), so a white-label font keeps its own scale.
      textStyle: (style ?? const TextStyle()).copyWith(
        fontWeight: text.titleSmall?.fontWeight,
      ),
    );
  }

  final AppButtonVariant variant;
  final Color background;
  final Color foreground;
  final double height;
  final EdgeInsets padding;
  final double iconSize;
  final TextStyle textStyle;

  /// [locked] keeps the enabled colors while the button waits (busy or success), so the lock
  /// does not flash the disabled gray.
  ButtonStyle style(BuildContext context, {required bool locked}) {
    final c = context.colors;
    final disabledBackground =
        background == Colors.transparent ? Colors.transparent : c.onSurface.withValues(alpha: 0.12);
    final disabledForeground = c.onSurface.withValues(alpha: 0.38);
    bool disabled(Set<WidgetState> states) => !locked && states.contains(WidgetState.disabled);
    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => disabled(states) ? disabledBackground : background,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => disabled(states) ? disabledForeground : foreground,
      ),
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) {
          return foreground.withValues(alpha: 0.10);
        }
        if (states.contains(WidgetState.hovered) || states.contains(WidgetState.focused)) {
          return foreground.withValues(alpha: 0.08);
        }
        return null;
      }),
      side: variant == AppButtonVariant.outline
          ? WidgetStateProperty.resolveWith(
              (states) => BorderSide(
                color: disabled(states) ? c.onSurface.withValues(alpha: 0.12) : c.outline,
                width: AppSizes.borderThin,
              ),
            )
          : null,
      textStyle: WidgetStatePropertyAll(textStyle),
      padding: WidgetStatePropertyAll(padding),
      minimumSize: WidgetStatePropertyAll(Size(height, height)),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: AppRadius.all),
      ),
      elevation: const WidgetStatePropertyAll(0),
      tapTargetSize: MaterialTapTargetSize.padded,
      // PressScale is the press feedback; a ripple on top would double it.
      splashFactory: NoSplash.splashFactory,
      animationDuration: context.duration((m) => m.fast),
    );
  }
}

/// Visual weight of an [AppIconButton] and an [AppToggleButton].
enum AppIconButtonVariant { standard, filled, tonal, outline }

Widget _iconButton(
  BuildContext context, {
  required AppIconButtonVariant variant,
  required Widget icon,
  required String tooltip,
  required VoidCallback? onPressed,
  required PressStyle? press,
  bool? isSelected,
  bool haptic = true,
}) {
  final style = ButtonStyle(
    animationDuration: context.duration((m) => m.fast),
    // PressScale is the press feedback; a ripple on top would double it.
    splashFactory: NoSplash.splashFactory,
  );
  return PressScale(
    enabled: onPressed != null,
    haptic: haptic,
    style: press ?? context.motion.buttonPress,
    child: _materialIconButton(
      variant,
      icon,
      tooltip,
      onPressed,
      isSelected,
      style,
    ),
  );
}

Widget _materialIconButton(
  AppIconButtonVariant variant,
  Widget icon,
  String tooltip,
  VoidCallback? onPressed,
  bool? isSelected,
  ButtonStyle style,
) {
  return switch (variant) {
    AppIconButtonVariant.standard => IconButton(
        icon: icon,
        tooltip: tooltip,
        onPressed: onPressed,
        isSelected: isSelected,
        style: style,
      ),
    AppIconButtonVariant.filled => IconButton.filled(
        icon: icon,
        tooltip: tooltip,
        onPressed: onPressed,
        isSelected: isSelected,
        style: style,
      ),
    AppIconButtonVariant.tonal => IconButton.filledTonal(
        icon: icon,
        tooltip: tooltip,
        onPressed: onPressed,
        isSelected: isSelected,
        style: style,
      ),
    AppIconButtonVariant.outline => IconButton.outlined(
        icon: icon,
        tooltip: tooltip,
        onPressed: onPressed,
        isSelected: isSelected,
        style: style,
      ),
  };
}

/// An icon-only button with a required [tooltip] (also its screen reader label) and an optional
/// count badge ([badgeCount]) or dot ([showBadgeDot]).
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.variant = AppIconButtonVariant.standard,
    this.badgeCount,
    this.showBadgeDot = false,
    this.press,
  });

  final IconData icon;

  /// What the button does ("Notificações", "Fechar"): shown on long press, read by screen readers.
  final String tooltip;
  final VoidCallback? onPressed;
  final AppIconButtonVariant variant;

  /// Count shown on the badge; null or 0 hides it. Over 99 shows "99+".
  final int? badgeCount;

  /// A dot with no number (something new, nothing to count).
  final bool showBadgeDot;

  /// How this button reacts to the press; null follows [AppMotion.buttonPress].
  final PressStyle? press;

  @override
  Widget build(BuildContext context) {
    final hasBadge = badgeCount != null || showBadgeDot;
    return _iconButton(
      context,
      variant: variant,
      tooltip: tooltip,
      onPressed: onPressed,
      press: press,
      icon: hasBadge
          ? AppBadgeIcon(
              count: badgeCount ?? 0,
              showDot: showBadgeDot,
              child: Icon(icon),
            )
          : Icon(icon),
    );
  }
}

/// An icon button that stays on or off (bold, pin, mute). The icon swaps from outline to filled
/// when [selected], with a light haptic tick. Screen readers hear the on/off state.
class AppToggleButton extends StatelessWidget {
  const AppToggleButton({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.icon,
    required this.selectedIcon,
    required this.tooltip,
    this.variant = AppIconButtonVariant.standard,
    this.press,
  });

  final bool selected;
  final ValueChanged<bool>? onChanged;

  /// Outline icon shown while off.
  final IconData icon;

  /// Filled icon shown while on.
  final IconData selectedIcon;
  final String tooltip;
  final AppIconButtonVariant variant;

  /// How this button reacts to the press; null follows [AppMotion.buttonPress].
  final PressStyle? press;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return Semantics(
      toggled: selected,
      child: _iconButton(
        context,
        variant: variant,
        tooltip: tooltip,
        isSelected: selected,
        press: press,
        // The selection tick replaces the tap tick: one vibration per change.
        haptic: false,
        onPressed: onChanged == null
            ? null
            : () {
                AppHaptic.selection.play();
                onChanged(!selected);
              },
        icon: IconSwap(
          child: Icon(
            selected ? selectedIcon : icon,
            key: ValueKey(selected),
          ),
        ),
      ),
    );
  }
}

/// The floating action button of the screen's main action.
///
/// [AppFab.extended] shows the icon and the [label]; set [isExtended] to false while the list
/// scrolls down and it collapses to the round icon (width animates, label fades). The label is
/// always the screen reader name, also when collapsed.
///
/// When it first appears, the button grows from [_entranceScale] with a spring
/// ([AppMotion.pressRelease]); under reduce motion it shows in place at once.
class AppFab extends StatelessWidget {
  /// Round icon button; [label] is its tooltip and screen reader name.
  const AppFab({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.heroTag,
    this.press,
  })  : isExtended = false,
        _extended = false;

  /// Icon plus label, collapsible through [isExtended].
  const AppFab.extended({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isExtended = true,
    this.heroTag,
    this.press,
  }) : _extended = true;

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// Only for [AppFab.extended]: false collapses it to the icon.
  final bool isExtended;

  /// Forwarded to [FloatingActionButton.heroTag]; give distinct tags when a route has two FABs.
  final Object? heroTag;

  /// How this button reacts to the press; null follows [AppMotion.buttonPress].
  final PressStyle? press;
  final bool _extended;

  /// Scale the entrance starts from: a small grow, not a pop from nothing.
  static const double _entranceScale = 0.95;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(
          begin: context.reduceMotion ? 1 : _entranceScale,
          end: 1,
        ),
        duration: context.duration((m) => m.medium),
        curve: context.motion.pressRelease,
        builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
        child: PressScale(
          enabled: onPressed != null,
          style: press ?? context.motion.buttonPress,
          child: _button(context),
        ),
      );

  Widget _button(BuildContext context) {
    if (!_extended) {
      return FloatingActionButton(
        onPressed: onPressed,
        // PressScale is the press feedback; a ripple on top would double it.
        splashColor: Colors.transparent,
        tooltip: label,
        heroTag: heroTag ?? const _DefaultFabHeroTag(),
        child: Icon(icon, size: AppSizes.iconLarge),
      );
    }
    final motion = context.motion;
    return Semantics(
      button: true,
      label: label,
      child: ExcludeSemantics(
        child: FloatingActionButton.extended(
          onPressed: onPressed,
          splashColor: Colors.transparent,
          heroTag: heroTag ?? const _DefaultFabHeroTag(),
          tooltip: isExtended ? null : label,
          extendedPadding: const EdgeInsetsDirectional.symmetric(
            horizontal: (AppSizes.fab - AppSizes.iconLarge) / 2,
          ),
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: AppSizes.iconLarge),
              AnimatedSize(
                duration: context.duration((m) => m.medium),
                curve: motion.emphasized,
                child: AnimatedOpacity(
                  opacity: isExtended ? 1 : 0,
                  duration: context.duration(
                    (m) => isExtended ? m.medium : m.exit,
                  ),
                  child: isExtended
                      ? Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: AppSpacing.s12,
                          ),
                          child: Text(label, maxLines: 1, softWrap: false),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Same default tag as [FloatingActionButton], so the FAB keeps its route-to-route Hero.
class _DefaultFabHeroTag {
  const _DefaultFabHeroTag();

  @override
  String toString() => '<default AppFab tag>';
}

/// Single choice among 2 to 5 short options, with a thumb that slides to the selected one.
///
/// Fills the available width (equal segments). From [AppSizes.largeTextScale] on, the labels
/// would break mid-word, so it becomes wrapping chips ([ChoicePicker]). Selecting gives a light
/// haptic tick; screen readers hear each option as a selectable button.
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
    this.keyOf,
    this.iconOf,
  });

  final List<T> options;
  final T selected;
  final String Function(T option) labelOf;
  final ValueChanged<T> onChanged;

  /// Optional key for each segment (or chip at large text), so tests and screens can find an option.
  final Key Function(T option)? keyOf;

  /// Optional icon before each label.
  final IconData? Function(T option)? iconOf;

  void _select(T option) {
    if (option == selected) return;
    AppHaptic.selection.play();
    onChanged(option);
  }

  @override
  Widget build(BuildContext context) {
    if (isLargeText(context)) {
      // The chips already give the selection haptic; here only the unchanged option is filtered out.
      return ChoicePicker<T>(
        options: options,
        selected: selected,
        labelOf: labelOf,
        keyOf: keyOf,
        onChanged: (option) {
          if (option != selected) onChanged(option);
        },
      );
    }
    final colors = context.colors;
    final motion = context.motion;
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    const inset = AppSpacing.s4;
    final inner = BorderRadius.circular(AppRadius.nested(AppRadius.standard, inset));
    final index = options.indexOf(selected);
    final count = options.length;
    final x = count <= 1 ? 0.0 : -1 + 2 * index / (count - 1);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? colors.surfaceContainer : colors.surfaceContainerHighest,
        borderRadius: AppRadius.all,
      ),
      child: Padding(
        padding: const EdgeInsets.all(inset),
        child: Stack(
          children: [
            if (index >= 0)
              Positioned.fill(
                child: AnimatedAlign(
                  alignment: AlignmentDirectional(x, 0),
                  duration: context.duration((m) => m.medium),
                  curve: motion.move,
                  child: FractionallySizedBox(
                    widthFactor: 1 / count,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: dark ? colors.surfaceContainerHighest : colors.surface,
                        borderRadius: inner,
                        boxShadow: AppShadows.soft(Theme.of(context).colorScheme),
                      ),
                    ),
                  ),
                ),
              ),
            Material(
              type: MaterialType.transparency,
              child: Row(
                children: [
                  for (final option in options)
                    Expanded(
                      child: _Segment(
                        key: keyOf?.call(option),
                        label: labelOf(option),
                        icon: iconOf?.call(option),
                        selected: option == selected,
                        radius: inner,
                        onTap: () => _select(option),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.radius,
    required this.onTap,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final BorderRadius radius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = (context.text.labelLarge ?? const TextStyle()).copyWith(
      color: selected ? colors.onSurface : colors.onSurfaceVariant,
      fontWeight: context.text.titleSmall?.fontWeight,
    );
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        splashFactory: NoSplash.splashFactory,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSizes.touchTarget - 2 * AppSpacing.s4,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s12,
              vertical: AppSpacing.s8,
            ),
            child: Center(
              child: AnimatedDefaultTextStyle(
                style: style,
                duration: context.duration((m) => m.fast),
                child: Text.rich(
                  TextSpan(
                    children: [
                      if (icon != null)
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              end: AppSpacing.s8,
                            ),
                            child: Icon(
                              icon,
                              size: AppSizes.iconSmall,
                              color: style.color,
                            ),
                          ),
                        ),
                      TextSpan(text: label),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Measures and options of [AppButtonVariant.highlight]. Everything has a default from the tokens,
/// so an app only sets what its brand changes.
@immutable
class AppHighlightStyle {
  const AppHighlightStyle({
    this.height = AppSizes.buttonLarge,
    this.radius = AppRadius.standard,
    this.compactHeight = AppSizes.buttonMedium,
    this.compactRadius = AppRadius.small,
    this.fontWeight,
    this.compact = false,
    this.glow = true,
    this.lift = AppSpacing.s4,
    this.shineDuration = const Duration(milliseconds: 3200),
    this.base,
    this.shine,
    this.onBase,
    this.shadow,
    this.focusRing,
  });

  /// Minimum height (never below the 48 tap target).
  final double height;
  final double radius;

  /// Height and radius used when [compact] is true (the button inside a search field, say).
  final double compactHeight;
  final double compactRadius;

  /// Weight of the label; null keeps the theme's emphasis weight.
  final FontWeight? fontWeight;

  /// Smaller button: [compactHeight], [compactRadius] and less horizontal padding.
  final bool compact;

  /// Colored shadow under the button; turn off where it would be noise.
  final bool glow;

  /// How far the button rises on hover, in logical pixels.
  final double lift;

  /// One pass of the shine band.
  final Duration shineDuration;

  /// Color overrides for this button only; null keeps the color from [AppHighlightTheme].
  final Color? base;
  final Color? shine;
  final Color? onBase;
  final Color? shadow;
  final Color? focusRing;

  /// The theme's [AppHighlightTheme] with this style's color overrides applied.
  AppHighlightTheme resolveColors(BuildContext context) => AppHighlightTheme.of(context).copyWith(
        base: base,
        shine: shine,
        onBase: onBase,
        shadow: shadow,
        focusRing: focusRing,
      );
}

/// Raises [child] while the mouse is over it, with the spring curve of the motion tokens.
class _HighlightLift extends StatefulWidget {
  const _HighlightLift({required this.lift, required this.child});

  final double lift;
  final Widget child;

  @override
  State<_HighlightLift> createState() => _HighlightLiftState();
}

class _HighlightLiftState extends State<_HighlightLift> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final lift = _hovered && !context.reduceMotion ? -widget.lift : 0.0;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: context.duration((m) => m.fast),
        curve: context.motion.pressRelease,
        transform: Matrix4.translationValues(0, lift, 0),
        child: widget.child,
      ),
    );
  }
}

/// Body of the highlight variant: shine, glow, focus ring, keyboard and semantics.
class _HighlightSurface extends StatefulWidget {
  const _HighlightSurface({
    required this.label,
    required this.style,
    required this.spec,
    required this.onTap,
    required this.enabled,
    required this.locked,
    required this.semanticsValue,
    required this.child,
  });

  final String label;

  /// Spoken state while busy or done; null when idle.
  final String? semanticsValue;
  final AppHighlightStyle style;
  final _ButtonSpec spec;

  /// Null while disabled or busy.
  final VoidCallback? onTap;

  /// False when the caller passed no action (dimmed); busy only locks.
  final bool enabled;
  final bool locked;
  final Widget child;

  @override
  State<_HighlightSurface> createState() => _HighlightSurfaceState();
}

class _HighlightSurfaceState extends State<_HighlightSurface> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.style.shineDuration,
  );
  bool _focused = false;

  bool get _shining => widget.enabled && !widget.locked;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncShine();
  }

  @override
  void didUpdateWidget(_HighlightSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = widget.style.shineDuration;
    _syncShine();
  }

  void _syncShine() {
    if (!_shining || context.reduceMotion) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final colors = style.resolveColors(context);
    final radius = BorderRadius.circular(
      style.compact ? style.compactRadius : style.radius,
    );
    final height = style.compact ? style.compactHeight : style.height;
    final onTap = widget.onTap;
    final active = widget.enabled;
    final textStyle = widget.spec.textStyle.copyWith(
      color: colors.onBase,
      fontWeight: style.fontWeight,
    );
    final body = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: math.max(height, AppSizes.buttonMedium),
        minWidth: AppSizes.buttonMedium,
      ),
      child: Padding(
        padding: style.compact
            ? const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: AppSpacing.s8,
              )
            : widget.spec.padding,
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: IconTheme.merge(
            data: IconThemeData(color: colors.onBase),
            child: DefaultTextStyle.merge(style: textStyle, child: widget.child),
          ),
        ),
      ),
    );
    // One node for the whole button: the label, the state and the tap action together.
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: widget.label,
      value: widget.semanticsValue,
      onTap: onTap,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: onTap != null,
        mouseCursor: onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowFocusHighlight: (focused) => setState(() => _focused = focused),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Opacity(
            opacity: active ? 1 : 0.5,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: radius,
                border: _focused && onTap != null
                    ? Border.all(
                        color: colors.focusRing,
                        width: AppSizes.borderFocus,
                      )
                    : null,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  boxShadow: style.glow && active
                      ? [
                          BoxShadow(
                            color: colors.shadow.withValues(alpha: 0.6),
                            blurRadius: AppSpacing.s32,
                            spreadRadius: -AppSpacing.s8,
                            offset: const Offset(0, AppSpacing.s12),
                          ),
                        ]
                      : null,
                ),
                child: ClipRRect(
                  borderRadius: radius,
                  child: RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) => DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            // A slight diagonal, like a 110deg CSS gradient.
                            begin: const Alignment(-1, -0.36),
                            end: const Alignment(1, 0.36),
                            colors: [colors.base, colors.shine, colors.base],
                            stops: const [0.4, 0.5, 0.6],
                            transform: _ShineSlide(_controller.value),
                          ),
                        ),
                        child: child,
                      ),
                      child: body,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Moves the gradient from off the left edge to off the right edge as [t] goes 0 -> 1.
class _ShineSlide extends GradientTransform {
  const _ShineSlide(this.t);

  final double t;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * (t * 2 - 1) * 1.2, 0, 0);
}
