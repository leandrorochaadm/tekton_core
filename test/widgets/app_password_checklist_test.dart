import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../screens/screen_test_utils.dart';

final _rules = [
  AppPasswordRule(label: 'Pelo menos 8 letras', isMet: (p) => p.length >= 8),
  AppPasswordRule(label: 'Uma letra maiúscula', isMet: (p) => p.contains(RegExp('[A-Z]'))),
  AppPasswordRule(label: 'Um número', isMet: (p) => p.contains(RegExp(r'\d'))),
  AppPasswordRule(label: 'Sem espaço no início', isMet: (p) => !p.startsWith(' ')),
];

Future<void> _pump(
  WidgetTester tester,
  String password, {
  List<AppPasswordRule>? rules,
  TektonPalette palette = TektonPalette.financialSober,
  bool reduceMotion = false,
}) {
  return pumpScreen(
    tester,
    Scaffold(body: AppPasswordChecklist(password: password, rules: rules ?? _rules)),
    palette: palette,
    reduceMotion: reduceMotion,
  );
}

Color _textColor(WidgetTester tester, String label) {
  final style = tester.widget<AnimatedDefaultTextStyle>(
    find.ancestor(of: find.text(label), matching: find.byType(AnimatedDefaultTextStyle)).first,
  );
  return style.style.color!;
}

/// Colors of the text as drawn right now (mid animation included).
Color _paintedColor(WidgetTester tester, String label) {
  return DefaultTextStyle.of(tester.element(find.text(label))).style.color!;
}

bool _iconActive(WidgetTester tester, int index) =>
    tester.widget<AppIconView>(find.byType(AppIconView).at(index)).active;

ThemeData _theme(WidgetTester tester) => Theme.of(tester.element(find.byType(AppPasswordChecklist)));

void main() {
  testWidgets('should show every rule unmet when password is empty', (tester) async {
    await _pump(tester, '');
    await tester.pumpAndSettle();

    final muted = _theme(tester).colorScheme.onSurfaceVariant;
    for (final (index, rule) in _rules.indexed) {
      // The rule about leading space is met by an empty password; the others are not.
      if (index == 3) continue;
      expect(_textColor(tester, rule.label), muted);
      expect(_iconActive(tester, index), isFalse);
    }
  });

  testWidgets('should turn only met rules green when typing', (tester) async {
    await _pump(tester, 'abcdefgh1');
    await tester.pumpAndSettle();

    final success = _theme(tester).extension<AppStatusColors>()!.success;
    final muted = _theme(tester).colorScheme.onSurfaceVariant;
    expect(_textColor(tester, 'Pelo menos 8 letras'), success);
    expect(_textColor(tester, 'Uma letra maiúscula'), muted);
    expect(_textColor(tester, 'Um número'), success);
    expect(_iconActive(tester, 0), isTrue);
    expect(_iconActive(tester, 1), isFalse);
  });

  testWidgets('should show every rule met when password satisfies all', (tester) async {
    await _pump(tester, 'Abcdefgh1');
    await tester.pumpAndSettle();

    final success = _theme(tester).extension<AppStatusColors>()!.success;
    for (final (index, rule) in _rules.indexed) {
      expect(_textColor(tester, rule.label), success);
      expect(_iconActive(tester, index), isTrue);
    }
  });

  testWidgets('should switch rule state at once when reduce motion is on', (tester) async {
    await _pump(tester, '', reduceMotion: true);
    await tester.pumpAndSettle();
    await _pump(tester, 'Abcdefgh1', reduceMotion: true);
    await tester.pump();

    final success = _theme(tester).extension<AppStatusColors>()!.success;
    expect(_paintedColor(tester, 'Um número'), isSameColorAs(success));
  });

  testWidgets('should animate rule state change by default', (tester) async {
    await _pump(tester, '');
    await tester.pumpAndSettle();
    await _pump(tester, 'Abcdefgh1');
    await tester.pump(const Duration(milliseconds: 40));

    final success = _theme(tester).extension<AppStatusColors>()!.success;
    final midway = _paintedColor(tester, 'Um número');
    expect(midway, isNot(success));
    expect(midway, isNot(_theme(tester).colorScheme.onSurfaceVariant));

    await tester.pumpAndSettle();
    expect(_paintedColor(tester, 'Um número'), isSameColorAs(success));
  });

  testWidgets('should take colors from theme with altPalette', (tester) async {
    for (final palette in [TektonPalette.financialSober, altPalette]) {
      await _pump(tester, 'abcdefgh', palette: palette);
      await tester.pumpAndSettle();

      final theme = AppTheme.lightOf(palette);
      expect(_textColor(tester, 'Pelo menos 8 letras'), theme.extension<AppStatusColors>()!.success);
      expect(_textColor(tester, 'Um número'), theme.colorScheme.onSurfaceVariant);
    }
  });

  testWidgets('should expose met state to screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, 'abcdefgh');
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Pelo menos 8 letras, atendido'), findsOneWidget);
    expect(find.bySemanticsLabel('Um número, não atendido'), findsOneWidget);
    expect(find.bySemanticsLabel('Um número'), findsNothing);
    handle.dispose();
  });

  testWidgets('should use custom state labels for screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(
      tester,
      Scaffold(
        body: AppPasswordChecklist(password: '', rules: _rules, metLabel: 'ok', unmetLabel: 'falta'),
      ),
    );

    expect(find.bySemanticsLabel('Um número, falta'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('should pass password untrimmed to rule', (tester) async {
    final received = <String>[];
    final rules = [
      AppPasswordRule(
        label: 'Espaço no início',
        isMet: (p) {
          received.add(p);
          return p.startsWith(' ');
        },
      ),
    ];
    await _pump(tester, ' abc ', rules: rules);

    expect(received, contains(' abc '));
    expect(received, isNot(contains('abc')));
  });
}
