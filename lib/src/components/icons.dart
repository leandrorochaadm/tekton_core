import '../icons/app_icons.dart';
import 'package:flutter/material.dart';
import '../motion/app_haptic.dart';

import '../craft/tabular_text.dart';
import '../motion/icon_swap.dart';
import '../motion/live_pulse.dart';
import '../motion/value_switcher.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';
import 'tone.dart';

/// Icon sizes from the tokens: 16, 20, 24 and 32.
enum AppIconSize {
  small(AppSizes.iconSmall),
  medium(AppSizes.iconMedium),
  large(AppSizes.iconLarge),
  xlarge(AppSizes.iconXLarge);

  const AppIconSize(this.value);

  final double value;
}

/// Text role an icon takes its color from: icons never get their own colors.
enum AppIconRole { primary, secondary, muted, accent }

/// Color of an [AppIconRole] in the current theme.
Color appIconRoleColor(BuildContext context, AppIconRole role) {
  final c = context.colors;
  return switch (role) {
    AppIconRole.primary => c.onSurface,
    AppIconRole.secondary => c.onSurfaceVariant,
    AppIconRole.muted => c.outline,
    AppIconRole.accent => c.primary,
  };
}

/// An icon sized by the tokens and colored by a text role, or by an [AppTone] when [tone] is given.
///
/// Changing [icon] cross-fades the old icon into the new one ([IconSwap]: scale 0.25 -> 1, blur -> 0);
/// under reduce motion the new icon shows at once. Decorative by default (hidden from screen readers);
/// pass [semanticLabel] when the icon alone carries meaning.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size = AppIconSize.medium,
    this.role = AppIconRole.secondary,
    this.tone,
    this.semanticLabel,
  });

  final IconData icon;
  final AppIconSize size;
  final AppIconRole role;

  /// Status color for the icon; when present it wins over [role] (color = the tone's accent).
  final AppTone? tone;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tone = this.tone;
    final result = IconSwap(
      child: Icon(
        icon,
        key: ValueKey(icon),
        size: size.value,
        color: tone == null
            ? appIconRoleColor(context, role)
            : context.tone(tone).accent,
        semanticLabel: semanticLabel,
      ),
    );
    return semanticLabel == null ? ExcludeSemantics(child: result) : result;
  }
}

/// Wraps an icon with a count badge (or a dot) that pops in and out.
///
/// The number slides when it changes ([ValueSwitcher]); past [max] it reads "99+". Screen
/// readers get the count as the value ("5", "mais de 99", "novo"). Under reduce motion the badge
/// appears and changes at once.
class AppBadgeIcon extends StatefulWidget {
  const AppBadgeIcon({
    super.key,
    required this.child,
    this.count = 0,
    this.showDot = false,
    this.max = 99,
    this.semanticLabel,
  });

  final Widget child;

  /// 0 hides the number.
  final int count;

  /// Dot with no number, shown when [count] is 0.
  final bool showDot;
  final int max;

  /// Name of what the icon stands for ("Notificações"), read before the count.
  final String? semanticLabel;

  /// Text shown for [count] with a [max] cap.
  static String labelFor(int count, {int max = 99}) =>
      count > max ? '$max+' : '$count';

  @override
  State<AppBadgeIcon> createState() => _AppBadgeIconState();
}

class _AppBadgeIconState extends State<AppBadgeIcon> {
  /// Scale a hidden badge rests at: it pops from half size, never from 0.
  static const double _hiddenScale = 0.5;

  /// Last number shown, kept while the badge leaves so it does not go blank mid-exit.
  String? _lastText;
  bool _lastWasNumber = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    final hasNumber = widget.count > 0;
    final visible = hasNumber || widget.showDot;
    if (visible) {
      _lastWasNumber = hasNumber;
      if (hasNumber) {
        _lastText = AppBadgeIcon.labelFor(widget.count, max: widget.max);
      }
    }
    final text = _lastText ?? '';
    final Widget badge = _lastWasNumber
        ? Container(
            constraints: const BoxConstraints(
              minWidth: AppSizes.badge,
              minHeight: AppSizes.badge,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
            decoration: BoxDecoration(
              color: colors.error,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            alignment: Alignment.center,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: AppSizes.badgeMaxTextScale,
              child: ValueSwitcher(
                valueKey: text,
                alignment: Alignment.center,
                child: Text(
                  text,
                  style: (context.text.labelSmall ?? const TextStyle())
                      .copyWith(color: colors.onError, height: 1)
                      .tabular,
                ),
              ),
            ),
          )
        : Container(
            width: AppSizes.badgeDot,
            height: AppSizes.badgeDot,
            decoration: BoxDecoration(
              color: colors.error,
              shape: BoxShape.circle,
            ),
          );
    final enter = context.duration((m) => m.fast);
    final exit = context.duration((m) => m.exit);
    final offset = _lastWasNumber ? -AppSpacing.s8 : 0.0;
    return Semantics(
      label: widget.semanticLabel,
      value: hasNumber
          ? (widget.count > widget.max
              ? 'mais de ${widget.max}'
              : '${widget.count}')
          : (widget.showDot ? 'novo' : null),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          widget.child,
          PositionedDirectional(
            top: _lastWasNumber ? -AppSpacing.s4 : 0,
            end: offset,
            child: ExcludeSemantics(
              child: AnimatedOpacity(
                opacity: visible ? 1 : 0,
                duration: visible ? enter : exit,
                curve: visible ? motion.emphasized : motion.exitCurve,
                child: AnimatedScale(
                  scale: visible ? 1 : _hiddenScale,
                  duration: visible ? enter : exit,
                  curve: visible ? motion.emphasized : motion.exitCurve,
                  child: badge,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// An icon centered in a rounded, tinted square: list leading, settings rows, empty states.
///
/// The corner follows the concentric rule: [insetFromParent] is the gap between the tile and the
/// edge of the rounded surface around it, and the radius is `AppRadius.nested(standard, inset)`.
class AppIconTile extends StatelessWidget {
  const AppIconTile({
    super.key,
    required this.icon,
    this.tone = AppTone.info,
    this.size = AppIconSize.medium,
    this.insetFromParent = AppSpacing.s4,
    this.semanticLabel,
  });

  final IconData icon;
  final AppTone tone;

  /// Size of the icon; the tile is 32, 40, 48 or 56.
  final AppIconSize size;
  final double insetFromParent;
  final String? semanticLabel;

  /// Side of the tile for an icon [size].
  static double dimensionFor(AppIconSize size) => switch (size) {
        AppIconSize.small => AppSpacing.s32,
        AppIconSize.medium => AppSizes.listTileLeading,
        AppIconSize.large => AppSpacing.s48,
        AppIconSize.xlarge => AppSizes.buttonLarge,
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.tone(tone);
    final tile = Container(
      width: dimensionFor(size),
      height: dimensionFor(size),
      decoration: BoxDecoration(
        color: colors.container,
        borderRadius: BorderRadius.circular(
          AppRadius.nested(AppRadius.standard, insetFromParent),
        ),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: size.value, color: colors.accent),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: tile);
    return Semantics(label: semanticLabel, image: true, child: tile);
  }
}

/// An on/off icon (favorite, pin, bookmark): outline while off, filled while on.
///
/// The icons cross-fade with [IconSwap]; only turning on adds a small scale pop (turning off is
/// quiet). With [onChanged] it is a 48 tap target with a light haptic tick; screen readers hear
/// the on/off state. Under reduce motion there is no pop.
class AppStateIcon extends StatefulWidget {
  const AppStateIcon({
    super.key,
    required this.selected,
    required this.icon,
    required this.selectedIcon,
    required this.semanticLabel,
    this.onChanged,
    this.tone = AppTone.info,
    this.size = AppIconSize.large,
  });

  final bool selected;
  final IconData icon;
  final IconData selectedIcon;

  /// What the icon toggles ("Favorito").
  final String semanticLabel;
  final ValueChanged<bool>? onChanged;

  /// Color of the filled icon; the outline uses the secondary text color.
  final AppTone tone;
  final AppIconSize size;

  @override
  State<AppStateIcon> createState() => _AppStateIconState();
}

class _AppStateIconState extends State<AppStateIcon>
    with SingleTickerProviderStateMixin {
  /// Peak of the pop: big enough to notice, small enough to stay a detail.
  static const double _popScale = 1.15;

  late final AnimationController _pop = AnimationController(vsync: this);
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1, end: _popScale), weight: 40),
    TweenSequenceItem(tween: Tween(begin: _popScale, end: 1), weight: 60),
  ]).animate(_pop);

  @override
  void didUpdateWidget(AppStateIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected && !context.reduceMotion) {
      _pop
        ..duration = context.motion.medium
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.selected
        ? context.tone(widget.tone).accent
        : context.colors.onSurfaceVariant;
    final icon = ScaleTransition(
      scale: _scale,
      child: IconSwap(
        child: Icon(
          widget.selected ? widget.selectedIcon : widget.icon,
          key: ValueKey(widget.selected),
          size: widget.size.value,
          color: color,
        ),
      ),
    );
    final onChanged = widget.onChanged;
    if (onChanged == null) {
      return Semantics(
        label: widget.semanticLabel,
        toggled: widget.selected,
        child: ExcludeSemantics(child: icon),
      );
    }
    return Semantics(
      toggled: widget.selected,
      child: IconButton(
        tooltip: widget.semanticLabel,
        isSelected: widget.selected,
        style: ButtonStyle(
          animationDuration: context.duration((m) => m.fast),
        ),
        onPressed: () {
          AppHaptic.selection.play();
          onChanged(!widget.selected);
        },
        icon: icon,
      ),
    );
  }
}

/// Heart favorite toggle, an [AppStateIcon] preset.
class AppFavoriteIcon extends StatelessWidget {
  const AppFavoriteIcon({
    super.key,
    required this.selected,
    this.onChanged,
    this.semanticLabel = 'Favorito',
    this.size = AppIconSize.large,
  });

  final bool selected;
  final ValueChanged<bool>? onChanged;
  final String semanticLabel;
  final AppIconSize size;

  @override
  Widget build(BuildContext context) => AppStateIcon(
        selected: selected,
        onChanged: onChanged,
        icon: AppIcons.heart.regular,
        selectedIcon: AppIcons.heart.fill,
        semanticLabel: semanticLabel,
        tone: AppTone.danger,
        size: size,
      );
}

/// A small colored dot for a status, beside an optional [label] ("Pago", "Online").
///
/// Static by default. [live] makes it pulse ([LivePulse]): only for something live right now.
/// The label keeps the status from being told by color alone.
class AppStatusDot extends StatelessWidget {
  const AppStatusDot({
    super.key,
    this.tone = AppTone.success,
    this.live = false,
    this.label,
    this.semanticLabel,
  });

  final AppTone tone;
  final bool live;
  final String? label;

  /// Screen reader text when there is no visible [label].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final color = context.tone(tone).accent;
    final Widget dot = live
        ? LivePulse(color: color, size: AppSizes.statusDot)
        : Container(
            width: AppSizes.statusDot,
            height: AppSizes.statusDot,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          );
    final label = this.label;
    if (label == null) {
      return Semantics(
        label: semanticLabel,
        child: ExcludeSemantics(child: dot),
      );
    }
    return Text.rich(
      TextSpan(
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.s8),
              child: ExcludeSemantics(child: dot),
            ),
          ),
          TextSpan(text: label),
        ],
      ),
      style: context.text.bodySmall?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    );
  }
}
