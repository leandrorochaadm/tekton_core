import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/charts/chart_touch.dart';

import 'chart_test_utils.dart';

/// A 300 x 100 touch area with three 100 px items over a strip with no item (the bottom 20 px); the parent never rebuilds with the new selection, like a
/// chart that has not reached its next frame yet.
Future<List<int?>> pumpTouch(WidgetTester tester, {int? selected}) async {
  final changes = <int?>[];
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 300,
          height: 100,
          child: ChartTouch(
            selected: selected,
            hitTest: (p) => p.dy < 80 ? p.dx ~/ 100 : null,
            onChanged: changes.add,
            child: const SizedBox.expand(),
          ),
        ),
      ),
    ),
  );
  return changes;
}

void main() {
  group('REQ-1154 touch', () {
    testWidgets('should vibrate and report once per new item, even before the chart rebuilds', (tester) async {
      final haptics = recordHaptics(tester);
      final changes = await pumpTouch(tester);
      final gesture = await tester.startGesture(const Offset(10, 50));
      // Several moves inside the same item, then into the next one, all within one frame.
      for (final x in [30.0, 50.0, 70.0, 150.0, 160.0]) {
        await gesture.moveTo(Offset(x, 50));
      }
      await gesture.up();
      expect(changes, [0, 1]);
      expect(haptics, hasLength(2));
    });

    testWidgets('should clear on a tap on the highlighted item and outside every item', (tester) async {
      final changes = await pumpTouch(tester, selected: 2);
      await tester.tapAt(const Offset(250, 50));
      expect(changes, [null]);

      final outside = await pumpTouch(tester, selected: 1);
      await tester.tapAt(const Offset(150, 90));
      expect(outside, [null]);
    });

    testWidgets('should keep the highlight when the drag leaves every item', (tester) async {
      final changes = await pumpTouch(tester);
      final gesture = await tester.startGesture(const Offset(250, 50));
      await gesture.moveTo(const Offset(290, 50));
      await gesture.moveTo(const Offset(150, 95));
      await gesture.up();
      expect(changes, [2]);
    });
  });
}
