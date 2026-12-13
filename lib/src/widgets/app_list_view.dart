import 'package:flutter/material.dart';

import 'staggered_entrance.dart';

/// A `ListView.builder` / `ListView.separated` whose items enter in cascade, with no setup on the screen.
///
/// Same parameters as the Flutter list. The first visible items of the first load fade and rise one after
/// the other ([StaggeredEntrance] inside a [StaggerScope]); items that scroll in later, a refresh and a
/// filter change show in place, so a list of a thousand items costs the same as one of ten. Under reduce
/// motion every item shows at once. Use it for every list of items; a `ListView(children:)` that only
/// scrolls a form stays a plain `ListView`.
///
/// For "load more" lists, pass [appendedFrom] with the first index of the page just appended: that page
/// enters in cascade (from its own first item) while the rows above stay still. The key of each widget
/// returned by [itemBuilder] is kept on the row wrapper, so [findItemIndexCallback] and per-item
/// `ValueKey`s still find a row (and keep its state) when it moves.
class AppListView extends StatelessWidget {
  const AppListView.builder({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.controller,
    this.padding,
    this.physics,
    this.shrinkWrap = false,
    this.primary,
    this.reverse = false,
    this.scrollDirection = Axis.vertical,
    this.cacheExtent,
    this.keyboardDismissBehavior = ScrollViewKeyboardDismissBehavior.manual,
    this.stagger = true,
    this.findItemIndexCallback,
    this.appendedFrom,
  }) : separatorBuilder = null;

  const AppListView.separated({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required IndexedWidgetBuilder this.separatorBuilder,
    this.controller,
    this.padding,
    this.physics,
    this.shrinkWrap = false,
    this.primary,
    this.reverse = false,
    this.scrollDirection = Axis.vertical,
    this.cacheExtent,
    this.keyboardDismissBehavior = ScrollViewKeyboardDismissBehavior.manual,
    this.stagger = true,
    this.findItemIndexCallback,
    this.appendedFrom,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  /// Only for [AppListView.separated]. A separator enters with the item above it.
  final IndexedWidgetBuilder? separatorBuilder;
  final ScrollController? controller;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final bool shrinkWrap;
  final bool? primary;
  final bool reverse;
  final Axis scrollDirection;
  final double? cacheExtent;
  final ScrollViewKeyboardDismissBehavior keyboardDismissBehavior;

  /// False turns the cascade off for this list (the list still works as a plain one).
  final bool stagger;

  /// Finds the item index of a keyed row after the list changes, so the row keeps its state when it
  /// moves. Returns item indices (separators excluded) in both constructors.
  final ChildIndexGetter? findItemIndexCallback;

  /// Index where the page just appended starts. Items from it on enter in cascade (counted from it) in the
  /// frame where this value changes; items before it stay still. Null keeps the first-load-only cascade.
  final int? appendedFrom;

  StaggeredEntrance _entrance(int index, Widget child) {
    final from = appendedFrom;
    final appended = from != null && index >= from;
    final key = child.key;
    return StaggeredEntrance(
      // The list finds a row by the key of its top widget. A GlobalKey cannot be used twice (and keeps the
      // row's state by itself), so only local keys are copied.
      key: key is LocalKey ? key : null,
      index: appended ? index - from : index,
      enabled: stagger && (from == null || appended),
      child: child,
    );
  }

  Widget _item(BuildContext context, int index) =>
      _entrance(index, itemBuilder(context, index));

  @override
  Widget build(BuildContext context) {
    final separator = separatorBuilder;
    final list = separator == null
        ? ListView.builder(
            itemCount: itemCount,
            itemBuilder: _item,
            findChildIndexCallback: findItemIndexCallback,
            controller: controller,
            padding: padding,
            physics: physics,
            shrinkWrap: shrinkWrap,
            primary: primary,
            reverse: reverse,
            scrollDirection: scrollDirection,
            cacheExtent: cacheExtent,
            keyboardDismissBehavior: keyboardDismissBehavior,
          )
        : ListView.separated(
            itemCount: itemCount,
            itemBuilder: _item,
            separatorBuilder: (context, index) =>
                _entrance(index, separator(context, index)),
            findItemIndexCallback: findItemIndexCallback,
            controller: controller,
            padding: padding,
            physics: physics,
            shrinkWrap: shrinkWrap,
            primary: primary,
            reverse: reverse,
            scrollDirection: scrollDirection,
            cacheExtent: cacheExtent,
            keyboardDismissBehavior: keyboardDismissBehavior,
          );
    return StaggerScope(replay: appendedFrom, child: list);
  }
}

/// A `GridView.builder` whose cells enter in cascade, with the same rules as [AppListView].
class AppGridView extends StatelessWidget {
  const AppGridView.builder({
    super.key,
    required this.gridDelegate,
    required this.itemCount,
    required this.itemBuilder,
    this.controller,
    this.padding,
    this.physics,
    this.shrinkWrap = false,
    this.primary,
    this.reverse = false,
    this.scrollDirection = Axis.vertical,
    this.cacheExtent,
    this.stagger = true,
  });

  final SliverGridDelegate gridDelegate;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final ScrollController? controller;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final bool shrinkWrap;
  final bool? primary;
  final bool reverse;
  final Axis scrollDirection;
  final double? cacheExtent;

  /// False turns the cascade off for this grid.
  final bool stagger;

  @override
  Widget build(BuildContext context) => StaggerScope(
        child: GridView.builder(
          gridDelegate: gridDelegate,
          itemCount: itemCount,
          itemBuilder: (context, index) => StaggeredEntrance(
            index: index,
            enabled: stagger,
            child: itemBuilder(context, index),
          ),
          controller: controller,
          padding: padding,
          physics: physics,
          shrinkWrap: shrinkWrap,
          primary: primary,
          reverse: reverse,
          scrollDirection: scrollDirection,
          cacheExtent: cacheExtent,
        ),
      );
}
