import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../components/component_test_utils.dart';
import '../motion/motion_test_utils.dart';
import '../screens/screen_test_utils.dart' as screens;

Finder _fadeOf(String text) => find.descendant(
      of: find.ancestor(
        of: find.text(text),
        matching: find.byType(StaggeredEntrance),
      ),
      matching: find.byType(FadeTransition),
    );

/// True while the row is still fading in (a row that already entered keeps a finished transition).
bool _entering(WidgetTester tester, String text) {
  final fades = _fadeOf(text);
  if (fades.evaluate().isEmpty) return false;
  return tester.widget<FadeTransition>(fades).opacity.value < 1;
}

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

  group('findItemIndexCallback and appendedFrom', () {
    Widget list(
      List<int> ids, {
      int? appendedFrom,
      bool separated = false,
      Map<int, int>? inits,
    }) {
      Widget row(BuildContext context, int index) {
        final id = ids[index];
        return SizedBox(
          key: ValueKey(id),
          height: 60,
          child: InitCounter(
            label: 'Item $id',
            onInit: () => inits?.update(id, (n) => n + 1, ifAbsent: () => 1),
          ),
        );
      }

      int? find(Key key) {
        final index = ids.indexOf((key as ValueKey<int>).value);
        return index < 0 ? null : index;
      }

      return SizedBox(
        height: 800,
        child: separated
            ? AppListView.separated(
                itemCount: ids.length,
                itemBuilder: row,
                separatorBuilder: (context, index) => const SizedBox.shrink(),
                findItemIndexCallback: find,
                appendedFrom: appendedFrom,
              )
            : AppListView.builder(
                itemCount: ids.length,
                itemBuilder: row,
                findItemIndexCallback: find,
                appendedFrom: appendedFrom,
              ),
      );
    }

    StaggeredEntrance entranceOf(WidgetTester tester, String text) =>
        tester.widget<StaggeredEntrance>(
          find.ancestor(
            of: find.text(text),
            matching: find.byType(StaggeredEntrance),
          ),
        );

    for (final separated in [false, true]) {
      testWidgets(
          'should keep a keyed row alive when it moves'
          '${separated ? ' (separated)' : ''}', (tester) async {
        final inits = <int, int>{};
        final ids = [for (var i = 0; i < 10; i++) i];
        await pumpMotion(
          tester,
          list(ids, separated: separated, inits: inits),
        );
        await tester.pumpAndSettle();

        // A row is inserted on top and a page is appended: every row moves.
        final moved = [-1, ...ids, for (var i = 10; i < 20; i++) i];
        await pumpMotion(
          tester,
          list(moved, appendedFrom: 11, separated: separated, inits: inits),
        );
        await tester.pumpAndSettle();
        expect(inits[0], 1, reason: 'row 0 kept its state');
        expect(inits[5], 1, reason: 'row 5 kept its state');
        expect(entranceOf(tester, 'Item 0').key, const ValueKey(0));
      });
    }

    testWidgets('should cascade only the appended page', (tester) async {
      final firstPage = [for (var i = 0; i < 10; i++) i];
      await pumpMotion(tester, list(firstPage));
      await tester.pumpAndSettle();

      final twoPages = [for (var i = 0; i < 20; i++) i];
      await pumpMotion(tester, list(twoPages, appendedFrom: 10));
      expect(
        _entering(tester, 'Item 3'),
        isFalse,
        reason: 'old rows stay still',
      );
      expect(_entering(tester, 'Item 10'), isTrue);
      expect(_entering(tester, 'Item 12'), isTrue);
      expect(entranceOf(tester, 'Item 10').index, 0);
      expect(entranceOf(tester, 'Item 12').index, 2);
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();

      // The same page again (a rebuild) and scrolling away and back do not replay it.
      await pumpMotion(tester, list(twoPages, appendedFrom: 10));
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, 2000));
      await tester.pump();
      expect(find.text('Item 0'), findsOneWidget);
      expect(_entering(tester, 'Item 10'), isFalse);
      expect(_entering(tester, 'Item 0'), isFalse);
    });

    testWidgets('should cascade the next page when appendedFrom moves on',
        (tester) async {
      await pumpMotion(tester, list([for (var i = 0; i < 4; i++) i]));
      await tester.pumpAndSettle();
      await pumpMotion(
        tester,
        list([for (var i = 0; i < 8; i++) i], appendedFrom: 4),
      );
      await tester.pumpAndSettle();
      await pumpMotion(
        tester,
        list([for (var i = 0; i < 12; i++) i], appendedFrom: 8),
      );
      expect(_entering(tester, 'Item 5'), isFalse);
      expect(_entering(tester, 'Item 8'), isTrue);
      expect(entranceOf(tester, 'Item 8').index, 0);
      await tester.pumpAndSettle();
    });

    testWidgets('should not cascade a refresh that drops appendedFrom',
        (tester) async {
      final ids = [for (var i = 0; i < 12; i++) i];
      await pumpMotion(tester, list(ids.sublist(0, 6)));
      await tester.pumpAndSettle();
      await pumpMotion(tester, list(ids, appendedFrom: 6));
      await tester.pumpAndSettle();
      await pumpMotion(tester, list(ids.reversed.toList()));
      expect(_entering(tester, 'Item 0'), isFalse);
      expect(_entering(tester, 'Item 11'), isFalse);
    });

    testWidgets('should show the appended page at once under reduce motion',
        (tester) async {
      await pumpMotion(
        tester,
        list([for (var i = 0; i < 6; i++) i]),
        reduceMotion: true,
      );
      await tester.pumpAndSettle();
      await pumpMotion(
        tester,
        list([for (var i = 0; i < 12; i++) i], appendedFrom: 6),
        reduceMotion: true,
      );
      expect(_entering(tester, 'Item 6'), isFalse);
      await expectSettledAtOnce(tester);
    });

    testWidgets('should not vibrate when a page is appended', (tester) async {
      final haptics = recordHaptics(tester);
      await pumpMotion(tester, list([for (var i = 0; i < 6; i++) i]));
      await tester.pumpAndSettle();
      await pumpMotion(
        tester,
        list([for (var i = 0; i < 12; i++) i], appendedFrom: 6),
      );
      await tester.pumpAndSettle();
      expect(haptics, isEmpty);
    });

    testWidgets('should render in light and dark at text scale 1 and 2',
        (tester) async {
      await expectRendersEverywhere(
        tester,
        () => list([for (var i = 0; i < 20; i++) i], appendedFrom: 10),
        scroll: false,
      );
    });

    testWidgets('should paint rows with the colors of the theme',
        (tester) async {
      for (final palette in [
        screens.altPalette,
        TektonPalette.financialSober,
      ]) {
        late Color painted;
        await screens.pumpScreen(
          tester,
          Scaffold(
            body: AppListView.builder(
              itemCount: 2,
              appendedFrom: 1,
              itemBuilder: (context, index) => Builder(
                builder: (context) {
                  painted = DefaultTextStyle.of(context).style.color!;
                  return Text('Item $index');
                },
              ),
            ),
          ),
          palette: palette,
        );
        await tester.pumpAndSettle();
        expect(painted, AppTheme.lightOf(palette).colorScheme.onSurface);
      }
    });
  });
}
