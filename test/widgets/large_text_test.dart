import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../components/component_test_utils.dart';
import '../motion/motion_test_utils.dart';
import '../screens/screen_test_utils.dart' as screens;

enum _Size { small, large }

Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(extensions: const [AppMotion()]),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: screen,
    ),
  );
}

void main() {
  Widget picker({required ValueChanged<_Size> onChanged}) => Scaffold(
        body: ChoicePicker<_Size>(
          options: _Size.values,
          selected: _Size.small,
          labelOf: (s) => switch (s) {
            _Size.small => 'Pequena',
            _Size.large => 'Grande',
          },
          onChanged: onChanged,
        ),
      );

  testWidgets('should show a segmented button at normal font', (tester) async {
    await pumpScreen(tester, picker(onChanged: (_) {}));
    expect(find.byType(SegmentedButton<_Size>), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
  });

  testWidgets('should switch to chips at 200% font', (tester) async {
    _Size? picked;
    await pumpScreen(
      tester,
      picker(onChanged: (s) => picked = s),
      textScale: 2,
    );
    expect(find.byType(SegmentedButton<_Size>), findsNothing);
    await tester.tap(find.text('Grande'));
    expect(picked, _Size.large);
  });

  testWidgets('should stack main and side at 200% font', (tester) async {
    const screen = Scaffold(
      body: StackOnLargeText(main: Text('ana@exemplo.com'), side: Text('A')),
    );
    await pumpScreen(tester, screen, textScale: 2);
    expect(find.byType(Column), findsWidgets);
    expect(
      tester.getTopLeft(find.text('A')).dy,
      greaterThan(tester.getTopLeft(find.text('ana@exemplo.com')).dy),
    );
  });

  testWidgets('should cap the title font scale at 1.5', (tester) async {
    await pumpScreen(
      tester,
      const Scaffold(body: ScreenTitle('Pedido confirmado')),
      textScale: 2,
    );
    final text = tester.widget<Text>(find.text('Pedido confirmado'));
    expect(text.textScaler!.scale(10), 15);
  });

  group('ChoicePicker keys, empty selection and haptics', () {
    String label(_Size s) => switch (s) {
          _Size.small => 'Pequena',
          _Size.large => 'Grande',
        };
    Key keyOf(_Size s) => ValueKey('size-${s.name}');

    Widget keyed({
      _Size? selected = _Size.small,
      ValueChanged<_Size>? onChanged,
    }) =>
        ChoicePicker<_Size>(
          options: _Size.values,
          selected: selected,
          labelOf: label,
          keyOf: keyOf,
          onChanged: onChanged ?? (_) {},
        );

    for (final scale in [1.0, 2.0]) {
      testWidgets('should key each option at normal and large text ($scale)', (tester) async {
        _Size? picked;
        await pumpComponent(
          tester,
          keyed(onChanged: (s) => picked = s),
          textScale: scale,
        );
        expect(find.byKey(keyOf(_Size.small)), findsOneWidget);
        expect(find.byKey(keyOf(_Size.large)), findsOneWidget);
        if (scale == 2) {
          expect(
            tester.widget(find.byKey(keyOf(_Size.large))),
            isA<ChoiceChip>(),
          );
        } else {
          expect(
            find.ancestor(
              of: find.byKey(keyOf(_Size.large)),
              matching: find.byType(SegmentedButton<_Size>),
            ),
            findsOneWidget,
          );
        }
        await tester.tap(find.byKey(keyOf(_Size.large)));
        expect(picked, _Size.large);
      });

      testWidgets('should start with no option selected when selected is null ($scale)', (tester) async {
        _Size? picked;
        await pumpComponent(
          tester,
          keyed(selected: null, onChanged: (s) => picked = s),
          textScale: scale,
        );
        if (scale == 2) {
          final chips = tester.widgetList<ChoiceChip>(find.byType(ChoiceChip));
          expect(chips.where((chip) => chip.selected), isEmpty);
        } else {
          final button = tester.widget<SegmentedButton<_Size>>(
            find.byType(SegmentedButton<_Size>),
          );
          expect(button.selected, isEmpty);
          expect(button.emptySelectionAllowed, isTrue);
        }
        await tester.tap(find.text('Grande'));
        expect(picked, _Size.large);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('should wrap each chip in PressScale and still call onChanged', (tester) async {
      final picked = <_Size>[];
      await pumpComponent(tester, keyed(onChanged: picked.add), textScale: 2);

      final chips = find.byType(ChoiceChip);
      expect(
        find.ancestor(of: chips, matching: find.byType(PressScale)),
        findsNWidgets(tester.widgetList(chips).length),
      );
      await tester.tap(find.text('Grande'));
      expect(picked, [_Size.large]);
    });

    testWidgets('should play selection haptic when a chip changes', (tester) async {
      final haptics = recordHaptics(tester);
      final picked = <_Size>[];
      await pumpComponent(tester, keyed(onChanged: picked.add), textScale: 2);
      await tester.tap(find.text('Grande'));
      expect(haptics, ['HapticFeedbackType.selectionClick']);

      await tester.tap(find.text('Pequena'));
      expect(
        haptics,
        hasLength(1),
        reason: 'the selected option is not a change',
      );
      expect(picked, [_Size.large, _Size.small]);
    });

    testWidgets('should play selection haptic when a segment changes', (tester) async {
      final haptics = recordHaptics(tester);
      await pumpComponent(tester, keyed());
      await tester.tap(find.text('Grande'));
      await tester.pumpAndSettle();
      expect(haptics, ['HapticFeedbackType.selectionClick']);
    });

    testWidgets('should render in light and dark at text scale 1 and 2', (tester) async {
      await expectRendersEverywhere(tester, () => keyed(selected: null));
    });

    Future<void> swapUnderReduceMotion(
      WidgetTester tester,
      double scale,
    ) async {
      await pumpComponent(
        tester,
        keyed(),
        textScale: scale,
        reduceMotion: true,
      );
      await tester.pumpAndSettle();
      await pumpComponent(
        tester,
        keyed(selected: _Size.large),
        textScale: scale,
        reduceMotion: true,
      );
    }

    testWidgets('should settle the segments at once under reduce motion', (tester) async {
      await swapUnderReduceMotion(tester, 1);
      await expectSettledAtOnce(tester);
    });

    testWidgets('should mark the chip at once under reduce motion', (tester) async {
      await swapUnderReduceMotion(tester, 2);
      await tester.pump();
      final large = tester.widget<ChoiceChip>(find.byKey(keyOf(_Size.large)));
      expect(large.selected, isTrue);
      // The select and checkmark animations are off. Only the chip's own Material keeps a fixed 75 ms
      // color fade that Flutter does not let us turn off (no movement).
      await tester.pump(const Duration(milliseconds: 80));
      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.takeException(), isNull);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('should take the selected color from the theme ($scale)', (tester) async {
        final seen = <Color?>{};
        for (final palette in [
          screens.altPalette,
          TektonPalette.financialSober,
        ]) {
          await screens.pumpScreen(
            tester,
            Scaffold(body: keyed()),
            palette: palette,
            textScale: scale,
          );
          await tester.pumpAndSettle();
          final colors = AppTheme.lightOf(palette).colorScheme;
          final painted = tester.renderObject<RenderParagraph>(find.text('Pequena')).text.style?.color;
          expect(painted, colors.onSecondaryContainer);
          seen.add(painted);
        }
        expect(seen, hasLength(2), reason: 'the color follows the palette');
      });
    }
  });
}
