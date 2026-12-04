import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

/// Pumps [child] in a phone-sized screen with the kit theme.
///
/// [scroll] wraps the child in a scroll view (most component galleries are taller than a phone).
Future<void> pumpComponent(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  double textScale = 1,
  bool reduceMotion = false,
  TargetPlatform? platform,
  bool scroll = true,
  Widget? bottomNavigationBar,
  Widget? floatingActionButton,
}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  ThemeData theme(ThemeData base) =>
      platform == null ? base : base.copyWith(platform: platform);
  await tester.pumpWidget(
    MaterialApp(
      theme: theme(AppTheme.light),
      darkTheme: theme(AppTheme.dark),
      themeMode:
          brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reduceMotion,
        ),
        child: app!,
      ),
      home: Scaffold(
        bottomNavigationBar: bottomNavigationBar,
        floatingActionButton: floatingActionButton,
        body: scroll ? SingleChildScrollView(child: child) : child,
      ),
    ),
  );
}

/// Renders [build] in light and dark, at text scale 1.0 and 2.0, and expects no exception
/// (overflow included) in any of them.
Future<void> expectRendersEverywhere(
  WidgetTester tester,
  Widget Function() build, {
  bool scroll = true,
  Widget? Function()? bottomNavigationBar,
}) async {
  for (final brightness in Brightness.values) {
    for (final scale in [1.0, 2.0]) {
      await pumpComponent(
        tester,
        build(),
        brightness: brightness,
        textScale: scale,
        scroll: scroll,
        bottomNavigationBar: bottomNavigationBar?.call(),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(
        tester.takeException(),
        isNull,
        reason: '$brightness at text scale $scale',
      );
    }
  }
}
