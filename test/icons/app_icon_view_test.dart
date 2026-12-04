import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../motion/motion_test_utils.dart';

void main() {
  const pair = AppIcons.home;

  Icon shownIcon(WidgetTester tester) => tester.widget<Icon>(find.byType(Icon));

  testWidgets('should show the regular outline by default', (tester) async {
    await pumpMotion(tester, const AppIconView(pair));
    expect(find.byIcon(pair.regular), findsOneWidget);
    expect(find.byIcon(pair.fill), findsNothing);
  });

  testWidgets('should swap to the fill through IconSwap when active',
      (tester) async {
    await pumpMotion(tester, const AppIconView(pair));
    await pumpMotion(tester, const AppIconView(pair, active: true));
    await tester.pump(const Duration(milliseconds: 30));
    expect(find.byType(IconSwap), findsOneWidget);
    expect(find.byIcon(pair.regular), findsOneWidget);
    expect(find.byIcon(pair.fill), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byIcon(pair.regular), findsNothing);
    expect(find.byIcon(pair.fill), findsOneWidget);
  });

  testWidgets('should swap at once under reduce motion', (tester) async {
    await pumpMotion(tester, const AppIconView(pair), reduceMotion: true);
    await pumpMotion(
      tester,
      const AppIconView(pair, active: true),
      reduceMotion: true,
    );
    await expectSettledAtOnce(tester);
    expect(find.byIcon(pair.regular), findsNothing);
    expect(find.byIcon(pair.fill), findsOneWidget);
  });

  testWidgets('should follow the weight of the surrounding text',
      (tester) async {
    await pumpMotion(
      tester,
      const DefaultTextStyle(
        style: TextStyle(fontWeight: FontWeight.w600),
        child: AppIconView(pair),
      ),
    );
    expect(shownIcon(tester).icon, pair.bold);
  });

  testWidgets('should prefer an explicit weight over the text weight',
      (tester) async {
    await pumpMotion(
      tester,
      const DefaultTextStyle(
        style: TextStyle(fontWeight: FontWeight.w600),
        child: AppIconView(pair, weight: AppIconWeight.light),
      ),
    );
    expect(shownIcon(tester).icon, pair.light);
  });

  for (final size in [
    AppSizes.iconSmall,
    AppSizes.iconMedium,
    AppSizes.iconLarge,
    AppSizes.iconXLarge,
  ]) {
    testWidgets('should draw at size $size', (tester) async {
      await pumpMotion(tester, AppIconView(pair, size: size));
      expect(tester.getSize(find.byType(Icon)), Size.square(size));
    });
  }

  testWidgets('should take size and color from IconTheme when not given',
      (tester) async {
    await pumpMotion(
      tester,
      const IconTheme(
        data:
            IconThemeData(size: AppSizes.iconMedium, color: Color(0xFF123456)),
        child: AppIconView(pair),
      ),
    );
    expect(
      tester.getSize(find.byType(Icon)),
      const Size.square(AppSizes.iconMedium),
    );
    final text = tester.widget<RichText>(
      find.descendant(
        of: find.byType(Icon),
        matching: find.byType(RichText),
      ),
    );
    expect(text.text.style?.color, const Color(0xFF123456));
  });

  testWidgets('should be excluded from semantics when decorative',
      (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMotion(tester, const AppIconView(pair));
    expect(find.bySemanticsLabel(RegExp('.+')), findsNothing);
    handle.dispose();
  });

  testWidgets('should expose the pt-BR label when given', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMotion(tester, const AppIconView(pair, semanticLabel: 'Início'));
    expect(find.bySemanticsLabel('Início'), findsOneWidget);
    handle.dispose();
  });
}
