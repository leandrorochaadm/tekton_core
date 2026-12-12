import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/celebration_burst.dart';
import 'package:tekton_core/src/theme/app_motion.dart';

import 'motion_test_utils.dart';

const _particlesKey = Key('celebration-particles');

Finder get _particles => find.byKey(_particlesKey);

/// Hosts a burst over a screen; the notifier rebuilds the parent without removing the burst.
Widget _host(
  ValueNotifier<int> rebuild, {
  bool play = true,
  VoidCallback? onDone,
  Key? particlesKey,
}) =>
    ValueListenableBuilder<int>(
      valueListenable: rebuild,
      builder: (context, value, _) => SizedBox(
        width: 300,
        height: 400,
        child: Stack(
          children: [
            Center(child: Text('screen $value')),
            Positioned.fill(
              child: CelebrationBurst(
                play: play,
                onDone: onDone,
                particlesKey: particlesKey,
              ),
            ),
          ],
        ),
      ),
    );

Future<ValueNotifier<int>> _pumpBurst(
  WidgetTester tester, {
  bool play = true,
  bool reduceMotion = false,
  VoidCallback? onDone,
  Key? particlesKey = _particlesKey,
}) async {
  final rebuild = ValueNotifier(0);
  addTearDown(rebuild.dispose);
  await pumpMotion(
    tester,
    _host(rebuild, play: play, onDone: onDone, particlesKey: particlesKey),
    reduceMotion: reduceMotion,
  );
  return rebuild;
}

/// Records the vibrations asked to the platform, by type.

void main() {
  group('CelebrationBurst haptic', () {
    testWidgets('should vibrate strongly once when it plays', (tester) async {
      final calls = recordHaptics(tester);
      final rebuild = await _pumpBurst(tester);
      rebuild.value++;
      await tester.pumpAndSettle();
      expect(calls, ['HapticFeedbackType.heavyImpact']);
    });

    testWidgets('should still vibrate under reduce motion', (tester) async {
      final calls = recordHaptics(tester);
      await _pumpBurst(tester, reduceMotion: true);
      await tester.pumpAndSettle();
      expect(calls, ['HapticFeedbackType.heavyImpact']);
    });

    testWidgets('should not vibrate when it does not play', (tester) async {
      final calls = recordHaptics(tester);
      await _pumpBurst(tester, play: false);
      await tester.pumpAndSettle();
      expect(calls, isEmpty);
    });

    testWidgets('should not vibrate when haptic is null', (tester) async {
      final calls = recordHaptics(tester);
      await pumpMotion(tester, const CelebrationBurst(haptic: null));
      await tester.pumpAndSettle();
      expect(calls, isEmpty);
    });
  });

  group('CelebrationBurst', () {
    testWidgets('should draw the confetti when it is inserted', (tester) async {
      var done = 0;
      await _pumpBurst(tester, onDone: () => done++);
      await tester.pump(const Duration(milliseconds: 16));

      expect(_particles, findsOneWidget);
      expect(done, 0);
      await tester.pumpAndSettle();
    });

    testWidgets('should keep playing until 3 s without calling onDone',
        (tester) async {
      var done = 0;
      await _pumpBurst(tester, onDone: () => done++);

      for (var ms = 0; ms < 2999; ms += 250) {
        await tester.pump(Duration(milliseconds: ms == 0 ? 16 : 250));
        expect(_particles, findsOneWidget);
        expect(done, 0);
      }
      await tester.pumpAndSettle();
    });

    testWidgets('should end at 3 s and call onDone once', (tester) async {
      var done = 0;
      await _pumpBurst(tester, onDone: () => done++);
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(done, 1);
      expect(_particles, findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('should take its duration from AppMotion.celebration',
        (tester) async {
      var done = 0;
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final rebuild = ValueNotifier(0);
      addTearDown(rebuild.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: const [AppMotion(celebration: Duration(seconds: 1))],
          ),
          home: Scaffold(
            body: _host(
              rebuild,
              onDone: () => done++,
              particlesKey: _particlesKey,
            ),
          ),
        ),
      );
      await tester.pump(); // first frame: the ticker starts counting here
      await tester.pump(const Duration(milliseconds: 999));
      expect(done, 0);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 1));
      expect(done, 1);
    });

    test('should map the controller value to a burst and its progress', () {
      final values = [0.0, 0.25, 0.5, 0.75, 0.999, 1.0];
      final phases = [for (final v in values) CelebrationBurst.burstPhase(v)];
      expect(phases.map((p) => p.index), [0, 1, 2, 3, 3, 3]);
      expect(phases.take(4).map((p) => p.progress), everyElement(0.0));
      expect(phases.last.progress, 1.0);
    });

    test('should have four bursts', () {
      final indexes = {
        for (var i = 0; i < 4; i++)
          CelebrationBurst.burstPhase(i / 4 + 0.01).index,
      };
      expect(indexes, {0, 1, 2, 3});
    });

    testWidgets('should not take touches nor be read by the screen reader',
        (tester) async {
      await _pumpBurst(tester);
      await tester.pump(const Duration(milliseconds: 16));

      expect(
        find.ancestor(
          of: _particles,
          matching:
              find.byWidgetPredicate((w) => w is IgnorePointer && w.ignoring),
        ),
        findsWidgets,
      );
      expect(
        find.ancestor(
          of: _particles,
          matching: find.byWidgetPredicate(
            (w) => w is ExcludeSemantics && w.excluding,
          ),
        ),
        findsWidgets,
      );
      await tester.pumpAndSettle();
    });

    testWidgets('should not play again when the screen rebuilds',
        (tester) async {
      var done = 0;
      final rebuild = await _pumpBurst(tester, onDone: () => done++);
      await tester.pump();
      await tester.pumpAndSettle();

      rebuild.value++;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      expect(_particles, findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
      expect(done, 1);
    });

    testWidgets('should draw nothing with reduce motion on', (tester) async {
      var done = 0;
      await _pumpBurst(tester, reduceMotion: true, onDone: () => done++);

      for (var i = 0; i < 10; i++) {
        expect(_particles, findsNothing);
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(done, 1);
      await expectSettledAtOnce(tester);
    });

    testWidgets('should draw nothing when it is not set to play',
        (tester) async {
      var done = 0;
      await _pumpBurst(tester, play: false, onDone: () => done++);
      await tester.pump(const Duration(milliseconds: 16));

      expect(_particles, findsNothing);
      expect(done, 1);
      await tester.pumpAndSettle();
    });

    testWidgets('should not call onDone when removed midway', (tester) async {
      var done = 0;
      await _pumpBurst(tester, onDone: () => done++);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 4));

      expect(tester.takeException(), isNull);
      expect(done, 0);
    });

    testWidgets('should paint without a particles key', (tester) async {
      await _pumpBurst(tester, particlesKey: null);
      await tester.pump(const Duration(milliseconds: 16));

      expect(
        find.descendant(
          of: find.byType(CelebrationBurst),
          matching: find.byType(CustomPaint),
        ),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
    });
  });
}
