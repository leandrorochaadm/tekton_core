import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import 'component_test_utils.dart';

void main() {
  const amber = AppHighlightTheme(
    base: Color(0xFFFFB000),
    shine: Color(0xFFFFD36B),
    onBase: Color(0xFF111111),
    shadow: Color(0xFFFFB000),
    focusRing: Color(0xFF0033FF),
  );

  // The gradient the shine paints, read from the first DecoratedBox that has one.
  LinearGradient gradientOf(WidgetTester tester) {
    final boxes = tester.widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(AppButton),
        matching: find.byType(DecoratedBox),
      ),
    );
    return boxes
        .map((b) => b.decoration)
        .whereType<BoxDecoration>()
        .map((d) => d.gradient)
        .whereType<LinearGradient>()
        .first;
  }

  Future<void> pumpHighlight(
    WidgetTester tester,
    Widget button, {
    bool reduceMotion = false,
    ThemeData? theme,
  }) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? AppTheme.light,
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: reduceMotion),
          child: app!,
        ),
        home: Scaffold(body: Center(child: button)),
      ),
    );
  }

  group('AppButtonVariant.highlight', () {
    testWidgets('should use the registered AppHighlightTheme colors', (
      tester,
    ) async {
      await pumpHighlight(
        tester,
        AppButton(
          label: 'Buscar',
          variant: AppButtonVariant.highlight,
          onPressed: () {},
        ),
        theme: AppTheme.light.copyWith(extensions: [...AppTheme.light.extensions.values, amber]),
      );
      final gradient = gradientOf(tester);
      expect(gradient.colors, [amber.base, amber.shine, amber.base]);
      final text = tester.widget<DefaultTextStyle>(
        find
            .ancestor(
              of: find.text('Buscar'),
              matching: find.byType(DefaultTextStyle),
            )
            .first,
      );
      expect(text.style.color, amber.onBase);
    });

    testWidgets('should derive the colors from the ColorScheme when absent', (
      tester,
    ) async {
      await pumpHighlight(
        tester,
        AppButton(
          label: 'Buscar',
          variant: AppButtonVariant.highlight,
          onPressed: () {},
        ),
      );
      final scheme = AppTheme.light.colorScheme;
      expect(gradientOf(tester).colors.first, scheme.primary);
      final derived = AppHighlightTheme.fromColorScheme(scheme);
      expect(derived.onBase, scheme.onPrimary);
      expect(derived.shine, isNot(derived.base));
      expect(tester.takeException(), isNull);
    });

    testWidgets('should keep the other variants untouched', (tester) async {
      await pumpHighlight(
        tester,
        AppButton(label: 'Salvar', onPressed: () {}),
      );
      expect(
        find.descendant(
          of: find.byType(AppButton),
          matching: find.byType(TextButton),
        ),
        findsOneWidget,
      );
      expect(find.byType(FocusableActionDetector), findsNothing);
    });

    testWidgets('should honor height, compact, glow and a 48 tap target', (
      tester,
    ) async {
      await pumpHighlight(
        tester,
        AppButton(
          label: 'Buscar',
          variant: AppButtonVariant.highlight,
          highlightStyle: const AppHighlightStyle(height: 60),
          onPressed: () {},
        ),
      );
      expect(tester.getSize(find.byType(AppButton)).height, 60);

      await pumpHighlight(
        tester,
        AppButton(
          label: 'Buscar',
          variant: AppButtonVariant.highlight,
          highlightStyle: const AppHighlightStyle(
            compact: true,
            compactHeight: 30,
            glow: false,
          ),
          onPressed: () {},
        ),
      );
      expect(tester.getSize(find.byType(AppButton)).height, 48);
      final shadows = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((b) => b.decoration)
          .whereType<BoxDecoration>()
          .where((d) => d.boxShadow != null);
      expect(shadows, isEmpty);
    });

    testWidgets('should paint the glow by default and drop it when disabled', (
      tester,
    ) async {
      bool hasGlow() => tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((b) => b.decoration)
          .whereType<BoxDecoration>()
          .any((d) => d.boxShadow != null);
      await pumpHighlight(
        tester,
        AppButton(
          label: 'Buscar',
          variant: AppButtonVariant.highlight,
          onPressed: () {},
        ),
      );
      expect(hasGlow(), isTrue);
      await pumpHighlight(
        tester,
        const AppButton(
          label: 'Buscar',
          variant: AppButtonVariant.highlight,
          onPressed: null,
        ),
      );
      expect(hasGlow(), isFalse);
    });

    testWidgets('should expand to the available width', (tester) async {
      await pumpHighlight(
        tester,
        AppButton(
          label: 'Entrar',
          expand: true,
          variant: AppButtonVariant.highlight,
          onPressed: () {},
        ),
      );
      expect(tester.getSize(find.byType(AppButton)).width, 390);
    });

    testWidgets('should lock while the future runs and run once', (
      tester,
    ) async {
      final completer = Completer<void>();
      var calls = 0;
      await pumpHighlight(
        tester,
        AppButton(
          label: 'Salvar',
          variant: AppButtonVariant.highlight,
          onPressed: () {
            calls++;
            return completer.future;
          },
        ),
      );
      await tester.tap(find.text('Salvar'));
      await tester.pump();
      await tester.tap(find.text('Salvar'), warnIfMissed: false);
      await tester.pump();
      expect(calls, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Salvar'));
      await tester.pump();
      expect(calls, 2);
    });

    testWidgets('should shake and report when the future fails', (
      tester,
    ) async {
      Object? received;
      await pumpHighlight(
        tester,
        AppButton(
          label: 'Salvar',
          variant: AppButtonVariant.highlight,
          onError: (error, _) => received = error,
          onPressed: () async => throw StateError('offline'),
        ),
      );
      await tester.tap(find.text('Salvar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 30));
      expect(received, isA<StateError>());
      final shifted = tester
          .widgetList<Transform>(
            find.descendant(
              of: find.byType(ShakeOnError),
              matching: find.byType(Transform),
            ),
          )
          .any((t) => t.transform.getTranslation().x.abs() > 0.1);
      expect(shifted, isTrue);
    });

    testWidgets('should show the success check and hand over', (tester) async {
      var done = 0;
      await pumpHighlight(
        tester,
        AppButton(
          label: 'Salvar',
          variant: AppButtonVariant.highlight,
          showSuccess: true,
          successLabel: 'Salvo',
          onSuccessDone: () => done++,
          onPressed: () async {},
        ),
      );
      await tester.tap(find.text('Salvar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(SuccessCheck), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pump(const Duration(milliseconds: 400));
      expect(done, 1);
    });

    testWidgets('should vibrate on tap', (tester) async {
      final calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          calls.add(call);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await pumpHighlight(
        tester,
        AppButton(
          label: 'Salvar',
          variant: AppButtonVariant.highlight,
          onPressed: () {},
        ),
      );
      await tester.tap(find.text('Salvar'));
      await tester.pump();
      expect(calls.any((c) => c.method == 'HapticFeedback.vibrate'), isTrue);
    });

    testWidgets('should animate the shine, and stop it with reduce motion', (
      tester,
    ) async {
      await pumpHighlight(
        tester,
        AppButton(
          label: 'Buscar',
          variant: AppButtonVariant.highlight,
          onPressed: () {},
        ),
      );
      expect(tester.hasRunningAnimations, isTrue);
      expect(find.byType(RepaintBoundary), findsWidgets);

      await pumpHighlight(
        tester,
        AppButton(
          label: 'Buscar',
          variant: AppButtonVariant.highlight,
          onPressed: () {},
        ),
        reduceMotion: true,
      );
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('should stop the shine when disabled and while busy', (
      tester,
    ) async {
      await pumpHighlight(
        tester,
        const AppButton(
          label: 'Buscar',
          variant: AppButtonVariant.highlight,
          onPressed: null,
        ),
      );
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);

      final completer = Completer<void>();
      await pumpHighlight(
        tester,
        AppButton(
          label: 'Buscar',
          variant: AppButtonVariant.highlight,
          onPressed: () => completer.future,
        ),
      );
      await tester.tap(find.text('Buscar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final busyFrame = gradientOf(tester).transform;
      await tester.pump(const Duration(milliseconds: 500));
      expect(gradientOf(tester).transform, equals(busyFrame));
      completer.complete();
      await tester.pump();
    });

    testWidgets('should activate by keyboard and show the focus ring', (
      tester,
    ) async {
      var taps = 0;
      await pumpHighlight(
        tester,
        AppButton(
          label: 'Buscar',
          variant: AppButtonVariant.highlight,
          onPressed: () => taps++,
        ),
        theme: AppTheme.light.copyWith(extensions: [...AppTheme.light.extensions.values, amber]),
      );
      FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final ring = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((b) => b.decoration)
          .whereType<BoxDecoration>()
          .any((d) => d.border != null);
      expect(ring, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(taps, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(taps, 2);
    });

    testWidgets('should expose button semantics with a tap action', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpHighlight(
        tester,
        AppButton(
          label: 'Buscar',
          variant: AppButtonVariant.highlight,
          onPressed: () {},
        ),
      );
      expect(find.semantics.byAction(SemanticsAction.tap), findsOneWidget);
      expect(find.semantics.byLabel('Buscar'), findsWidgets);
      handle.dispose();
    });

    testWidgets('should render with icons in light and dark', (tester) async {
      await expectRendersEverywhere(
        tester,
        () => AppButton(
          label: 'Buscar',
          variant: AppButtonVariant.highlight,
          leadingIcon: Icons.add,
          trailingIcon: Icons.chevron_right,
          onPressed: () {},
        ),
      );
    });
  });

  group('AppHighlightTheme', () {
    test('should lerp and copy', () {
      final other = amber.copyWith(base: const Color(0xFF000000));
      expect(amber.lerp(other, 1).base, const Color(0xFF000000));
      expect(amber.lerp(null, 1), amber);
    });

    testWidgets('should let the style override the theme colors for one button', (
      tester,
    ) async {
      await pumpHighlight(
        tester,
        AppButton(
          label: 'Assinar',
          variant: AppButtonVariant.highlight,
          highlightStyle: const AppHighlightStyle(
            base: Color(0xFF123456),
            shine: Color(0xFFABCDEF),
          ),
          onPressed: () {},
        ),
        theme: AppTheme.light.copyWith(extensions: const [amber]),
      );
      await tester.pump();

      final gradient = gradientOf(tester);
      expect(gradient.colors.first, const Color(0xFF123456));
      expect(gradient.colors[1], const Color(0xFFABCDEF));
    });
  });
}
