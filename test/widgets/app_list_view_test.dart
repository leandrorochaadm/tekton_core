import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/widgets/app_list_view.dart';
import 'package:tekton_core/src/widgets/staggered_entrance.dart';

import '../motion/motion_test_utils.dart';

Finder _fadeOf(String text) => find.descendant(
      of: find.ancestor(
        of: find.text(text),
        matching: find.byType(StaggeredEntrance),
      ),
      matching: find.byType(FadeTransition),
    );

Widget _row(BuildContext context, int index) =>
    SizedBox(height: 80, child: Text('Item $index'));

void main() {
  testWidgets('should enter in cascade with no setup and only the first items',
      (tester) async {
    await pumpMotion(
      tester,
      const SizedBox(
        height: 800,
        child: AppListView.builder(itemCount: 1000, itemBuilder: _row),
      ),
    );
    expect(find.byType(StaggerScope), findsOneWidget);
    expect(_fadeOf('Item 0'), findsOneWidget);
    expect(_fadeOf('Item 7'), findsOneWidget);
    expect(_fadeOf('Item 8'), findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('should not replay when scrolling away and back', (tester) async {
    await pumpMotion(
      tester,
      const SizedBox(
        height: 800,
        child: AppListView.builder(itemCount: 1000, itemBuilder: _row),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -4000));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 8000));
    await tester.pump();
    expect(find.text('Item 0'), findsOneWidget);
    expect(_fadeOf('Item 0'), findsNothing);
  });

  testWidgets('should enter separators with the item above them',
      (tester) async {
    await pumpMotion(
      tester,
      SizedBox(
        height: 800,
        child: AppListView.separated(
          itemCount: 3,
          itemBuilder: _row,
          separatorBuilder: (context, index) => Text('Sep $index'),
        ),
      ),
    );
    expect(_fadeOf('Sep 0'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('should show in place when stagger is off', (tester) async {
    await pumpMotion(
      tester,
      const SizedBox(
        height: 800,
        child: AppListView.builder(
          itemCount: 3,
          itemBuilder: _row,
          stagger: false,
        ),
      ),
    );
    expect(_fadeOf('Item 0'), findsNothing);
  });

  testWidgets('should show in place under reduce motion', (tester) async {
    await pumpMotion(
      tester,
      const SizedBox(
        height: 800,
        child: AppListView.builder(itemCount: 3, itemBuilder: _row),
      ),
      reduceMotion: true,
    );
    expect(_fadeOf('Item 0'), findsNothing);
    await expectSettledAtOnce(tester);
  });

  testWidgets('should cascade the cells of a grid', (tester) async {
    await pumpMotion(
      tester,
      const SizedBox(
        height: 800,
        child: AppGridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
          ),
          itemCount: 20,
          itemBuilder: _row,
        ),
      ),
    );
    expect(_fadeOf('Item 0'), findsOneWidget);
    expect(_fadeOf('Item 9'), findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('should pass scrollDirection and reverse to the grid',
      (tester) async {
    await pumpMotion(
      tester,
      const SizedBox(
        height: 200,
        child: AppGridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
          ),
          itemCount: 20,
          itemBuilder: _row,
          scrollDirection: Axis.horizontal,
          reverse: true,
        ),
      ),
    );
    final grid = tester.widget<GridView>(find.byType(GridView));
    expect(grid.scrollDirection, Axis.horizontal);
    expect(grid.reverse, isTrue);
    expect(_fadeOf('Item 0'), findsOneWidget);
    await tester.pumpAndSettle();
  });
}
