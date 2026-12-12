import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/widgets/staggered_entrance.dart';

import '../motion/motion_test_utils.dart';

Finder _fadeOf(String text) => find.descendant(
      of: find.ancestor(
        of: find.text(text),
        matching: find.byType(StaggeredEntrance),
      ),
      matching: find.byType(FadeTransition),
    );

double _opacityOf(WidgetTester tester, String text) =>
    tester.widget<FadeTransition>(_fadeOf(text).first).opacity.value;

void main() {
  group('StaggeredEntrance without a scope', () {
    testWidgets('should fade and rise, then settle', (tester) async {
      await pumpMotion(
        tester,
        const StaggeredEntrance(index: 0, child: Text('Item 0')),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(_opacityOf(tester, 'Item 0'), lessThan(1));
      expect(
        find.descendant(
          of: find.byType(StaggeredEntrance),
          matching: find.byType(SlideTransition),
        ),
        findsOneWidget,
      );
      await tester.pumpAndSettle();
      expect(_opacityOf(tester, 'Item 0'), 1);
    });

    testWidgets('should wait longer for a later index', (tester) async {
      await pumpMotion(
        tester,
        const Column(
          children: [
            StaggeredEntrance(index: 0, child: Text('Item 0')),
            StaggeredEntrance(index: 5, child: Text('Item 5')),
          ],
        ),
      );
      await tester.pump(const Duration(milliseconds: 150));
      expect(_opacityOf(tester, 'Item 0'), greaterThan(0));
      expect(_opacityOf(tester, 'Item 5'), 0);
      await tester.pumpAndSettle();
    });

    testWidgets('should show in place past the stagger limit', (tester) async {
      await pumpMotion(
        tester,
        const StaggeredEntrance(index: 8, child: Text('Item 8')),
      );
      expect(_fadeOf('Item 8'), findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('should show in place when disabled', (tester) async {
      await pumpMotion(
        tester,
        const StaggeredEntrance(
          index: 0,
          enabled: false,
          child: Text('Item 0'),
        ),
      );
      expect(_fadeOf('Item 0'), findsNothing);
    });

    testWidgets('should show in place under reduce motion', (tester) async {
      await pumpMotion(
        tester,
        const StaggeredEntrance(index: 0, child: Text('Item 0')),
        reduceMotion: true,
      );
      expect(_fadeOf('Item 0'), findsNothing);
      await expectSettledAtOnce(tester);
    });
  });

  group('StaggeredEntrance inside a StaggerScope', () {
    Widget host(List<String> items) => StaggerScope(
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++)
                StaggeredEntrance(
                  key: ValueKey(items[i]),
                  index: i,
                  child: Text(items[i]),
                ),
            ],
          ),
        );

    testWidgets('should animate only the items of the first frame with items',
        (tester) async {
      await pumpMotion(tester, host(['A', 'B']));
      expect(_fadeOf('A'), findsOneWidget);
      expect(_fadeOf('B'), findsOneWidget);
      await tester.pumpAndSettle();

      // A refresh or a filter that brings new items: they show in place.
      await pumpMotion(tester, host(['C', 'D']));
      expect(_fadeOf('C'), findsNothing);
      expect(_fadeOf('D'), findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('should open the window only when the first item arrives',
        (tester) async {
      await pumpMotion(tester, host([]));
      await tester.pump();
      await pumpMotion(tester, host(['A']));
      expect(_fadeOf('A'), findsOneWidget);
      await tester.pumpAndSettle();
    });
  });
}
