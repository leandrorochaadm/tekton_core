import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/word_reveal.dart';

import 'motion_test_utils.dart';

double _opacity(WidgetTester tester, String word) => tester
    .widget<FadeTransition>(
      find
          .ancestor(of: find.text(word), matching: find.byType(FadeTransition))
          .first,
    )
    .opacity
    .value;

void main() {
  testWidgets('should show words one after the other', (tester) async {
    await pumpMotion(tester, const WordReveal('Você conseguiu hoje'));
    await tester.pump(const Duration(milliseconds: 60));
    expect(_opacity(tester, 'Você '), greaterThan(_opacity(tester, 'hoje')));
    await tester.pumpAndSettle();
    expect(_opacity(tester, 'hoje'), 1);
  });

  testWidgets('should read the whole text at once', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMotion(tester, const WordReveal('Você conseguiu hoje'));
    expect(find.bySemanticsLabel('Você conseguiu hoje'), findsOneWidget);
    await tester.pumpAndSettle();
    handle.dispose();
  });

  testWidgets('should show plain text under reduce motion', (tester) async {
    await pumpMotion(
      tester,
      const WordReveal('Você conseguiu hoje'),
      reduceMotion: true,
    );
    expect(find.text('Você conseguiu hoje'), findsOneWidget);
    await expectSettledAtOnce(tester);
  });

  testWidgets('should keep a centered text centered under reduce motion',
      (tester) async {
    await pumpMotion(
      tester,
      const WordReveal(
        'Você conseguiu hoje',
        alignment: WrapAlignment.center,
      ),
      reduceMotion: true,
    );
    final text = tester.widget<Text>(find.text('Você conseguiu hoje'));
    expect(text.textAlign, TextAlign.center);
  });

  testWidgets('should reveal the new words when the text grows',
      (tester) async {
    await pumpMotion(tester, const WordReveal('Olá'));
    await tester.pumpAndSettle();
    await pumpMotion(tester, const WordReveal('Olá, Maria'));
    await tester.pump(const Duration(milliseconds: 30));
    expect(tester.takeException(), isNull);
    expect(_opacity(tester, 'Maria'), lessThan(1));
    await tester.pumpAndSettle();
    expect(_opacity(tester, 'Maria'), 1);
  });
}
