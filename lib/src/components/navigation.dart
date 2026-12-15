import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../motion/app_haptic.dart';
import '../motion/icon_swap.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.dart';
import 'icons.dart';

/// Size of the Material 3 navigation indicator (the pill behind the selected icon).
const Size _indicatorSize = Size(64, 32);

/// Spring of the sliding indicator: damping ratio ~0.7, so it passes the new tab a little and settles
/// back (about 5% of the distance), without the wobble of `AppMotion.springBouncy`.
const SpringDescription _indicatorSpring = SpringDescription(mass: 1, stiffness: 400, damping: 28);

/// Extra width the indicator gains per pixel/second of speed while sliding: it stretches a little in
/// motion and goes back to its size as it lands.
const double _stretchPerVelocity = 0.012;

/// Most the indicator stretches while sliding, in logical pixels.
const double _maxStretch = 20;

/// Peak scale of the icon "jump" when its tab becomes selected.
const double _iconPopScale = 1.15;

/// Height of the Material 3 navigation bar when the theme sets none.
const double _barHeight = 80;

/// One tab of an [AppNavigationBar]: outline [icon] while idle, filled [selectedIcon] when
/// selected, plus an optional count badge.
@immutable
class AppNavDestination {
  const AppNavDestination({
    this.key,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badgeCount = 0,
    this.showBadgeDot = false,
  });

  /// Identifies this tab in tests (`find.byKey`); it must not repeat between destinations.
  final Key? key;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int badgeCount;
  final bool showBadgeDot;
}

/// The bottom navigation bar, where the delight of a tab change lives:
/// - the indicator slides from the old tab to the new one on a spring, passing it a little and
///   settling back, and stretches slightly while it moves;
/// - the new tab's icon jumps (grows to 1.15 and back) and swaps from outline to filled ([IconSwap]);
/// - a light haptic tick ([AppHaptic.selection]) goes with the tap; badges pop in and out.
///
/// Keep the body change short and discreet (a cross-fade): the bar carries the motion. Give the bar a
/// place outside the tab pages (a `StatefulShellRoute` shell), so it is not rebuilt per tab and the
/// indicator can slide. Under reduce motion the indicator and the icon land at once. Labels are always
/// shown (icons alone are guesswork) and capped in size by the Material bar.
class AppNavigationBar extends StatefulWidget {
  /// A [centerAction] is a button placed in the middle of the bar, between the
  /// destinations before [centerActionIndex] and the ones from it on. It is not
  /// a destination: it takes no index, never gets the indicator and calls only
  /// its own callback. Both come together.
  const AppNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.centerAction,
    this.centerActionIndex,
  })  : assert(
          (centerAction == null) == (centerActionIndex == null),
          'centerAction and centerActionIndex come together',
        ),
        assert(
          centerActionIndex == null || (centerActionIndex > 0 && centerActionIndex < destinations.length),
          'centerActionIndex must sit between two destinations',
        );

  /// Key of the slot around [centerAction], for tests.
  @visibleForTesting
  static const Key centerActionKey = ValueKey<String>('app-navigation-bar-center-action');

  /// Key of the sliding indicator, for tests.
  @visibleForTesting
  static const Key indicatorKey = ValueKey<String>('AppNavigationBar.indicator');

  final List<AppNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget? centerAction;
  final int? centerActionIndex;

  @override
  State<AppNavigationBar> createState() => _AppNavigationBarState();
}

class _AppNavigationBarState extends State<AppNavigationBar> with SingleTickerProviderStateMixin {
  final GlobalKey _stackKey = GlobalKey();
  late List<GlobalKey> _iconKeys = _keysFor(widget.destinations.length);

  /// Horizontal center of the indicator, in the bar's coordinates.
  late final AnimationController _slide = AnimationController.unbounded(vsync: this);

  /// Vertical center of the indicator; `null` until the first layout is measured.
  double? _centerY;

  /// Tab the indicator is resting on or heading to.
  int? _placedIndex;

  bool _syncScheduled = false;

  static List<GlobalKey> _keysFor(int count) => List.generate(count, (_) => GlobalKey());

  @override
  void didUpdateWidget(AppNavigationBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.destinations.length != widget.destinations.length) {
      _iconKeys = _keysFor(widget.destinations.length);
      _placedIndex = null;
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  /// Measures the selected icon after layout and moves the indicator there: on a spring when the tab
  /// changed, at once on the first layout, under reduce motion or when only the layout changed.
  void _scheduleSync() {
    if (_syncScheduled) return;
    _syncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncScheduled = false;
      if (mounted) _sync();
    });
  }

  void _sync() {
    final stack = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    final icon = _iconKeys[widget.selectedIndex].currentContext?.findRenderObject() as RenderBox?;
    if (stack == null || icon == null || !stack.hasSize || !icon.hasSize) {
      return;
    }
    final center = icon.localToGlobal(icon.size.center(Offset.zero), ancestor: stack);

    final tabChanged = _placedIndex != null && _placedIndex != widget.selectedIndex;
    if (tabChanged && !context.reduceMotion) {
      _slide.animateWith(
        SpringSimulation(
          _indicatorSpring,
          _slide.value,
          center.dx,
          _slide.velocity,
        ),
      );
    } else if ((tabChanged || !_slide.isAnimating) && _slide.value != center.dx) {
      // Setting the same value still notifies listeners and schedules a frame.
      _slide.value = center.dx;
    }
    _placedIndex = widget.selectedIndex;
    if (_centerY != center.dy) setState(() => _centerY = center.dy);
  }

  void _select(int index) {
    if (index != widget.selectedIndex) unawaited(AppHaptic.selection.play());
    widget.onSelected(index);
  }

  /// The bar with a center action: two halves of the same width around it, so
  /// it sits exactly in the middle whatever the number of destinations.
  Widget _centeredRow(BuildContext context, Widget Function(int i) icon) {
    final split = widget.centerActionIndex!;
    Widget half(int from, int to) => Expanded(
          child: Row(
            children: [
              for (var i = from; i < to; i++)
                Expanded(
                  child: _CenteredBarDestination(
                    key: widget.destinations[i].key,
                    label: widget.destinations[i].label,
                    selected: i == widget.selectedIndex,
                    showIndicator: _centerY == null,
                    onTap: () => _select(i),
                    icon: icon(i),
                  ),
                ),
            ],
          ),
        );
    return SafeArea(
      child: SizedBox(
        height: NavigationBarTheme.of(context).height ?? _barHeight,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            half(0, split),
            Center(
              widthFactor: 1,
              child: KeyedSubtree(key: AppNavigationBar.centerActionKey, child: widget.centerAction!),
            ),
            half(split, widget.destinations.length),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _scheduleSync();
    final navTheme = NavigationBarTheme.of(context);
    final scheme = context.colors;

    Widget icon(int i) {
      final d = widget.destinations[i];
      final selected = i == widget.selectedIndex;
      return KeyedSubtree(
        key: _iconKeys[i],
        child: AppBadgeIcon(
          count: d.badgeCount,
          showDot: d.showBadgeDot,
          child: _IconPop(
            selected: selected,
            child: IconSwap(
              child: Icon(
                selected ? d.selectedIcon : d.icon,
                key: ValueKey(selected),
              ),
            ),
          ),
        ),
      );
    }

    return Material(
      color: navTheme.backgroundColor ?? scheme.surfaceContainer,
      child: Stack(
        key: _stackKey,
        children: [
          if (_centerY != null)
            _SlidingIndicator(
              key: AppNavigationBar.indicatorKey,
              slide: _slide,
              centerY: _centerY!,
              color: navTheme.indicatorColor ?? scheme.secondaryContainer,
              shape: navTheme.indicatorShape ?? const StadiumBorder(),
            ),
          // The bar draws on top with no background and no indicator of its own: the pill above slides
          // between tabs, which the Material indicator (fixed in each tab) cannot do.
          if (widget.centerAction == null)
            NavigationBar(
              selectedIndex: widget.selectedIndex,
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              shadowColor: Colors.transparent,
              elevation: 0,
              // Until the first layout is measured the Material indicator stands in for the pill, so the
              // bar never shows a frame without one (no blink on the first frame).
              indicatorColor:
                  _centerY == null ? navTheme.indicatorColor ?? scheme.secondaryContainer : Colors.transparent,
              animationDuration: context.duration((m) => m.medium),
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: _select,
              destinations: [
                for (var i = 0; i < widget.destinations.length; i++)
                  NavigationDestination(
                    key: widget.destinations[i].key,
                    label: widget.destinations[i].label,
                    icon: icon(i),
                    selectedIcon: icon(i),
                  ),
              ],
            )
          else
            _centeredRow(context, icon),
        ],
      ),
    );
  }
}

/// A destination of the bar with a center action, drawn like Material's
/// [NavigationDestination]: a 32 high icon area with the label under it.
class _CenteredBarDestination extends StatelessWidget {
  const _CenteredBarDestination({
    super.key,
    required this.label,
    required this.selected,
    required this.showIndicator,
    required this.onTap,
    required this.icon,
  });

  final String label;
  final bool selected;

  /// Draws the static pill, the stand-in until the sliding one is placed.
  final bool showIndicator;
  final VoidCallback onTap;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final navTheme = NavigationBarTheme.of(context);
    final scheme = context.colors;
    final states = {if (selected) WidgetState.selected};
    final shape = navTheme.indicatorShape ?? const StadiumBorder();
    final labelStyle = navTheme.labelTextStyle?.resolve(states) ??
        context.text.labelMedium?.copyWith(color: selected ? scheme.onSurface : scheme.onSurfaceVariant);
    final iconTheme = navTheme.iconTheme?.resolve(states) ??
        IconThemeData(
          size: AppSizes.iconLarge,
          color: selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
        );
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkResponse(
          onTap: onTap,
          containedInkWell: true,
          highlightShape: BoxShape.rectangle,
          highlightColor: Colors.transparent,
          customBorder: shape,
          overlayColor: navTheme.overlayColor,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: _indicatorSize.height,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (showIndicator && selected)
                      DecoratedBox(
                        decoration: ShapeDecoration(
                          color: navTheme.indicatorColor ?? scheme.secondaryContainer,
                          shape: shape,
                        ),
                        child: SizedBox.fromSize(size: _indicatorSize),
                      ),
                    IconTheme.merge(data: iconTheme, child: icon),
                  ],
                ),
              ),
              Padding(
                padding: navTheme.labelPadding ?? const EdgeInsets.only(top: AppSpacing.s4),
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: AppSizes.badgeMaxTextScale,
                  child: Text(label, style: labelStyle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The pill behind the selected icon, centered on [slide] and stretched by its speed.
class _SlidingIndicator extends AnimatedWidget {
  const _SlidingIndicator({
    super.key,
    required this.slide,
    required this.centerY,
    required this.color,
    required this.shape,
  }) : super(listenable: slide);

  final AnimationController slide;
  final double centerY;
  final Color color;
  final ShapeBorder shape;

  @override
  Widget build(BuildContext context) {
    final stretch = (slide.velocity.abs() * _stretchPerVelocity).clamp(0.0, _maxStretch);
    final width = _indicatorSize.width + stretch;
    return Positioned(
      left: slide.value - width / 2,
      top: centerY - _indicatorSize.height / 2,
      width: width,
      height: _indicatorSize.height,
      child: DecoratedBox(decoration: ShapeDecoration(color: color, shape: shape)),
    );
  }
}

/// Makes the icon jump (1 -> [_iconPopScale] -> 1) when its tab becomes selected.
class _IconPop extends StatefulWidget {
  const _IconPop({required this.selected, required this.child});

  final bool selected;
  final Widget child;

  @override
  State<_IconPop> createState() => _IconPopState();
}

class _IconPopState extends State<_IconPop> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  static final Animatable<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 1.0, end: _iconPopScale).chain(CurveTween(curve: Curves.easeOut)),
      weight: 40,
    ),
    TweenSequenceItem(
      tween: Tween(begin: _iconPopScale, end: 1.0).chain(CurveTween(curve: Curves.easeOutBack)),
      weight: 60,
    ),
  ]);

  @override
  void didUpdateWidget(_IconPop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected && !context.reduceMotion) {
      _controller
        ..duration = context.motion.slow
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(scale: _controller.drive(_scale), child: widget.child);
}
