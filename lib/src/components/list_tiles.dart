import '../icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';

import '../craft/tabular_text.dart';
import '../motion/animated_count.dart';
import '../motion/expand_reveal.dart';
import '../motion/icon_swap.dart';
import '../motion/press_scale.dart';
import '../motion/value_switcher.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';
import 'tone.dart';

/// Share of the row width the trailing slot may take before it wraps: the title keeps the rest.
const double _trailingMaxShare = 0.45;

/// The press scale of a list row: half of [AppMotion.pressScale]. Rows are tapped all the time,
/// so the feedback stays subtle.
double _subtleScale(BuildContext context) =>
    1 - (1 - context.motion.pressScale) / 2;

/// A list row: leading, title, subtitle and trailing, with a subtle press and a selected state.
///
/// Rows are 56 tall (48 when [dense]) and grow with the text at large font sizes. The trailing
/// slot takes at most 45% of the width and wraps beyond it, so the title is never squeezed out.
/// On iOS the press shows a highlight without the Material ripple.
class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.dense = false,
    this.haptic = true,
  });

  final String title;
  final String? subtitle;

  /// Avatar or icon tile; keep it [AppSizes.listTileLeading] wide so titles line up.
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool selected;
  final bool dense;

  /// Light haptic tick of the press on tap. Turn it off when [onTap] gives its own haptic, so one
  /// tap vibrates once (selection rows tick with [HapticFeedback.selectionClick]).
  final bool haptic;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final reduce = context.reduceMotion;
    final content = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: dense ? AppSizes.listTileDense : AppSizes.listTile,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: dense ? AppSpacing.s8 : AppSpacing.s12,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            spacing: AppSpacing.s16,
            children: [
              if (leading != null) leading!,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: (dense ? text.bodyMedium : text.bodyLarge)
                          ?.copyWith(color: colors.onSurface),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: text.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (trailing != null)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth.isFinite
                        ? constraints.maxWidth * _trailingMaxShare
                        : double.infinity,
                  ),
                  child: trailing,
                ),
            ],
          ),
        ),
      ),
    );
    final Widget body = AnimatedContainer(
      duration: context.duration((m) => m.fast),
      color: selected ? colors.secondaryContainer : Colors.transparent,
      child: Material(
        type: MaterialType.transparency,
        child: onTap == null
            ? content
            : InkWell(
                onTap: onTap,
                // iOS shows a highlight without the ripple; reduce motion shows neither (both fade).
                splashFactory: context.isCupertino || reduce
                    ? NoSplash.splashFactory
                    : null,
                highlightColor: reduce ? Colors.transparent : null,
                child: content,
              ),
      ),
    );
    return Semantics(
      // Only a selected row announces a selection state; plain rows are not selectable.
      selected: selected ? true : null,
      child: onTap == null
          ? body
          : PressScale(
              scale: _subtleScale(context),
              haptic: haptic,
              child: body,
            ),
    );
  }
}

/// A change against a previous value: arrow, sign and amount in a semantic color.
///
/// Green when the change is good, red when it is bad ([higherIsBetter] says which way is good),
/// neutral at zero. The text slides up or down with the direction when it changes. Screen readers
/// hear "subiu", "caiu" or "sem mudança" instead of the arrow.
class AppChangeIndicator extends StatelessWidget {
  const AppChangeIndicator({
    super.key,
    required this.change,
    required this.format,
    this.higherIsBetter = true,
    this.comparison,
  });

  final num change;

  /// Formats the absolute change ("R$ 120,00", "12%").
  final String Function(num) format;
  final bool higherIsBetter;

  /// What the change compares to ("em relação a outubro"), shown after the amount.
  final String? comparison;

  @override
  Widget build(BuildContext context) {
    final up = change > 0;
    final down = change < 0;
    final tone = !up && !down
        ? AppTone.neutral
        : (up == higherIsBetter ? AppTone.success : AppTone.danger);
    final color = context.tone(tone).accent;
    final amount = format(change.abs());
    final suffix = comparison == null ? '' : ' $comparison';
    final sign = up ? '+' : (down ? '−' : '');
    final visible = '$sign$amount$suffix';
    final spoken = up
        ? 'subiu $amount$suffix'
        : (down ? 'caiu $amount$suffix' : 'sem mudança$suffix');
    final style = (context.text.bodySmall ?? const TextStyle())
        .copyWith(color: color)
        .tabular;
    return Semantics(
      label: spoken,
      child: ExcludeSemantics(
        child: ValueSwitcher(
          valueKey: visible,
          direction: down ? AxisDirection.down : AxisDirection.up,
          child: Text.rich(
            TextSpan(
              children: [
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: AppSpacing.s4,
                    ),
                    child: Icon(
                      up
                          ? AppIcons.arrowUp.regular
                          : (down
                              ? AppIcons.arrowDown.regular
                              : AppIcons.remove.regular),
                      size: AppSizes.iconSmall,
                      color: color,
                    ),
                  ),
                ),
                TextSpan(text: visible),
              ],
            ),
            style: style,
          ),
        ),
      ),
    );
  }
}

/// One side of an [AppSwipeTile]: what a swipe does.
@immutable
class AppSwipeAction {
  const AppSwipeAction({
    required this.icon,
    required this.label,
    required this.onTriggered,
    this.tone = AppTone.neutral,
    this.dismisses = false,
  });

  /// Removes the row ("Apagar"). [onTriggered] runs after the row leaves.
  factory AppSwipeAction.delete({
    required VoidCallback onTriggered,
    String label = 'Apagar',
    IconData? icon,
  }) =>
      AppSwipeAction(
        icon: icon ?? AppIcons.delete.regular,
        label: label,
        onTriggered: onTriggered,
        tone: AppTone.danger,
        dismisses: true,
      );

  /// Moves the row away ("Arquivar"). [onTriggered] runs after the row leaves.
  factory AppSwipeAction.archive({
    required VoidCallback onTriggered,
    String label = 'Arquivar',
    IconData? icon,
  }) =>
      AppSwipeAction(
        icon: icon ?? AppIcons.archive.regular,
        label: label,
        onTriggered: onTriggered,
        tone: AppTone.info,
        dismisses: true,
      );

  final IconData icon;

  /// Verb shown under the icon and read by screen readers as a custom action.
  final String label;
  final VoidCallback onTriggered;
  final AppTone tone;

  /// True: the row slides out and the caller removes the item. False: the row snaps back.
  final bool dismisses;
}

/// A row with swipe actions on one or both sides (delete, archive, mark as read).
///
/// While dragging, the background is quiet; past [threshold] it fills with the action color,
/// the icon grows to full size and the phone gives one haptic tick, so the user knows letting go
/// will act. Undo-friendly: a dismissing action calls [AppSwipeAction.onTriggered] after the row
/// left; remove the item from your list there and offer "Desfazer" (e.g. `showAppToast` with an
/// action). Reinserting an item with the same [id] brings the row back. Screen readers get the
/// actions as custom actions, no swipe needed.
class AppSwipeTile extends StatefulWidget {
  const AppSwipeTile({
    super.key,
    required this.id,
    required this.child,
    this.startAction,
    this.endAction,
    this.threshold = 0.4,
  });

  /// Stable id of the item (its database id), used as the row key.
  final Object id;
  final Widget child;

  /// Revealed by swiping from the start edge (left to right in pt-BR).
  final AppSwipeAction? startAction;

  /// Revealed by swiping from the end edge (right to left in pt-BR).
  final AppSwipeAction? endAction;

  /// Fraction of the width to drag before letting go triggers the action.
  final double threshold;

  @override
  State<AppSwipeTile> createState() => _AppSwipeTileState();
}

class _AppSwipeTileState extends State<AppSwipeTile> {
  bool _reached = false;

  AppSwipeAction? _actionFor(DismissDirection direction) =>
      direction == DismissDirection.startToEnd
          ? widget.startAction
          : widget.endAction;

  void _onUpdate(DismissUpdateDetails details) {
    if (details.reached && !details.previousReached) {
      HapticFeedback.mediumImpact();
    }
    if (details.reached != _reached) {
      setState(() => _reached = details.reached);
    }
  }

  @override
  Widget build(BuildContext context) {
    final start = widget.startAction;
    final end = widget.endAction;
    final direction = switch ((start != null, end != null)) {
      (true, true) => DismissDirection.horizontal,
      (true, false) => DismissDirection.startToEnd,
      (false, true) => DismissDirection.endToStart,
      (false, false) => DismissDirection.none,
    };
    Widget? background(AppSwipeAction? action, AlignmentDirectional align) =>
        action == null
            ? null
            : _SwipeBackground(
                action: action,
                alignment: align,
                reached: _reached,
              );
    final startBackground = background(start, AlignmentDirectional.centerStart);
    final endBackground = background(end, AlignmentDirectional.centerEnd);
    return Semantics(
      customSemanticsActions: {
        for (final action in [
          if (start != null) start,
          if (end != null) end,
        ])
          CustomSemanticsAction(label: action.label): action.onTriggered,
      },
      child: Dismissible(
        key: ValueKey(widget.id),
        direction: direction,
        dismissThresholds: {
          DismissDirection.startToEnd: widget.threshold,
          DismissDirection.endToStart: widget.threshold,
        },
        movementDuration: context.duration((m) => m.medium),
        resizeDuration: context.reduceMotion ? null : context.motion.exit,
        onUpdate: _onUpdate,
        background: startBackground ?? endBackground,
        secondaryBackground: startBackground == null ? null : endBackground,
        confirmDismiss: (direction) async {
          final action = _actionFor(direction);
          if (action == null) return false;
          if (action.dismisses) return true;
          action.onTriggered();
          return false;
        },
        onDismissed: (direction) => _actionFor(direction)?.onTriggered(),
        child: widget.child,
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.action,
    required this.alignment,
    required this.reached,
  });

  /// Icon scale before the threshold: present, but visibly "not yet".
  static const double _restScale = 0.8;

  final AppSwipeAction action;
  final AlignmentGeometry alignment;
  final bool reached;

  @override
  Widget build(BuildContext context) {
    final tone = context.tone(action.tone);
    final colors = context.colors;
    final duration = context.duration((m) => m.fast);
    final foreground = reached ? tone.onAccent : colors.onSurfaceVariant;
    return ExcludeSemantics(
      child: AnimatedContainer(
        duration: duration,
        color: reached ? tone.accent : colors.surfaceContainerHighest,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
        alignment: alignment,
        child: AnimatedScale(
          scale: reached ? 1 : _restScale,
          duration: duration,
          curve: context.motion.emphasized,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(action.icon, color: foreground, size: AppSizes.iconLarge),
              Text(
                action.label,
                style: context.text.labelSmall?.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A row that opens a section below it, with a chevron that turns as it opens.
///
/// The section grows in with [ExpandReveal] and leaves the tree when closed. Screen readers hear
/// the expanded or collapsed state.
class AppExpandableTile extends StatefulWidget {
  const AppExpandableTile({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.leading,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;

  /// The section shown while expanded.
  final Widget child;
  final bool initiallyExpanded;
  final ValueChanged<bool>? onExpansionChanged;

  @override
  State<AppExpandableTile> createState() => _AppExpandableTileState();
}

class _AppExpandableTileState extends State<AppExpandableTile> {
  late bool _expanded = widget.initiallyExpanded;

  void _toggle() {
    setState(() => _expanded = !_expanded);
    widget.onExpansionChanged?.call(_expanded);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: _expanded,
          child: AppListTile(
            title: widget.title,
            subtitle: widget.subtitle,
            leading: widget.leading,
            onTap: _toggle,
            trailing: AnimatedRotation(
              turns: _expanded ? 0.5 : 0,
              duration: context.duration((m) => m.medium),
              curve: context.motion.emphasized,
              child: Icon(
                AppIcons.chevronDown.regular,
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
        ExpandReveal(expanded: _expanded, child: widget.child),
      ],
    );
  }
}

/// How an [AppSelectableTile] selects: many at once, or one of a group.
enum AppSelectionMode { checkbox, radio }

/// A row that is chosen by tapping anywhere on it, with a check box or radio mark at the end.
///
/// The mark fills and the check swaps in ([IconSwap]); tapping gives a light haptic tick. Screen
/// readers hear the checked state (and the group for radios). A selected radio row ignores taps.
class AppSelectableTile extends StatelessWidget {
  const AppSelectableTile({
    super.key,
    required this.title,
    required this.selected,
    required this.onChanged,
    this.subtitle,
    this.leading,
    this.mode = AppSelectionMode.checkbox,
    this.dense = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool selected;
  final ValueChanged<bool>? onChanged;
  final AppSelectionMode mode;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final radio = mode == AppSelectionMode.radio;
    return MergeSemantics(
      child: Semantics(
        checked: selected,
        inMutuallyExclusiveGroup: radio,
        child: AppListTile(
          title: title,
          subtitle: subtitle,
          leading: leading,
          dense: dense,
          // The selection tick below is this row's only haptic.
          haptic: false,
          onTap: onChanged == null
              ? null
              : () {
                  if (radio && selected) return;
                  HapticFeedback.selectionClick();
                  onChanged(!selected);
                },
          trailing: _SelectionMark(selected: selected, radio: radio),
        ),
      ),
    );
  }
}

class _SelectionMark extends StatelessWidget {
  const _SelectionMark({required this.selected, required this.radio});

  /// Radio dot scale while off: it grows from half size, never from 0.
  static const double _dotRestScale = 0.5;

  final bool selected;
  final bool radio;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final duration = context.duration((m) => m.fast);
    const size = AppSizes.iconMedium;
    final border = Border.all(
      color: selected ? colors.primary : colors.outline,
      width: AppSizes.borderFocus,
    );
    if (radio) {
      return AnimatedContainer(
        duration: duration,
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, border: border),
        alignment: Alignment.center,
        child: AnimatedOpacity(
          opacity: selected ? 1 : 0,
          duration: duration,
          child: AnimatedScale(
            scale: selected ? 1 : _dotRestScale,
            duration: duration,
            curve: context.motion.emphasized,
            child: Container(
              width: size / 2,
              height: size / 2,
              decoration: BoxDecoration(
                color: colors.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      );
    }
    return AnimatedContainer(
      duration: duration,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: selected ? colors.primary : Colors.transparent,
        border: selected ? null : border,
        borderRadius: BorderRadius.circular(AppRadius.nestedMin),
      ),
      alignment: Alignment.center,
      child: IconSwap(
        child: selected
            ? Icon(
                AppIcons.check.regular,
                key: const ValueKey(true),
                size: AppSizes.iconSmall,
                color: colors.onPrimary,
              )
            : const SizedBox.shrink(key: ValueKey(false)),
      ),
    );
  }
}

/// A row with a label and a number that counts to each new value, plus an optional change.
///
/// The number is tabular ([AnimatedCount]); the change uses [AppChangeIndicator].
class AppValueTile extends StatelessWidget {
  const AppValueTile({
    super.key,
    required this.label,
    required this.value,
    required this.format,
    this.change,
    this.formatChange,
    this.higherIsBetter = true,
    this.leading,
    this.onTap,
  });

  final String label;
  final num value;
  final String Function(num) format;

  /// Difference from the previous value; null hides the indicator.
  final num? change;

  /// Formats the change; defaults to [format].
  final String Function(num)? formatChange;
  final bool higherIsBetter;
  final Widget? leading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final change = this.change;
    return AppListTile(
      title: label,
      leading: leading,
      onTap: onTap,
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedCount(
            value: value,
            format: format,
            style: context.text.titleMedium?.copyWith(
              color: context.colors.onSurface,
            ),
          ),
          if (change != null)
            AppChangeIndicator(
              change: change,
              format: formatChange ?? format,
              higherIsBetter: higherIsBetter,
            ),
        ],
      ),
    );
  }
}

/// A row that opens another screen, with a chevron at the end and an optional current [value]
/// ("Português", "Ligado"). On iOS the chevron is the small, quiet iOS one.
class AppNavigationTile extends StatelessWidget {
  const AppNavigationTile({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.leading,
    this.value,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final cupertino = context.isCupertino;
    final chevron = Icon(
      AppIcons.chevronRight.regular,
      size: cupertino ? AppSizes.iconSmall : AppSizes.iconLarge,
      color: cupertino ? colors.outline : colors.onSurfaceVariant,
    );
    return AppListTile(
      title: title,
      subtitle: subtitle,
      leading: leading,
      onTap: onTap,
      trailing: Text.rich(
        TextSpan(
          children: [
            if (value != null) TextSpan(text: '$value '),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: ExcludeSemantics(child: chevron),
            ),
          ],
        ),
        textAlign: TextAlign.end,
        style: context.text.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
