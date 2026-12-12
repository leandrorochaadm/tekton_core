import 'package:flutter/material.dart';

import 'staggered_entrance.dart';

/// A `ListView.builder` / `ListView.separated` whose items enter in cascade, with no setup on the screen.
///
/// Same parameters as the Flutter list. The first visible items of the first load fade and rise one after
/// the other ([StaggeredEntrance] inside a [StaggerScope]); items that scroll in later, a refresh and a
/// filter change show in place, so a list of a thousand items costs the same as one of ten. Under reduce
/// motion every item shows at once. Use it for every list of items; a `ListView(children:)` that only
/// scrolls a form stays a plain `ListView`.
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

  Widget _item(BuildContext context, int index) => StaggeredEntrance(
        index: index,
        enabled: stagger,
        child: itemBuilder(context, index),
      );

  @override
  Widget build(BuildContext context) {
    final separator = separatorBuilder;
    final list = separator == null
        ? ListView.builder(
            itemCount: itemCount,
            itemBuilder: _item,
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
            separatorBuilder: (context, index) => StaggeredEntrance(
              index: index,
              enabled: stagger,
              child: separator(context, index),
            ),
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
    return StaggerScope(child: list);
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
