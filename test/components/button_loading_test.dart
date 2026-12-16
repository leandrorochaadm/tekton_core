import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import 'component_test_utils.dart';

void main() {
  for (final variant in [AppButtonVariant.primary, AppButtonVariant.highlight]) {
    group('AppButton.loading ${variant.name}', () {
      final semanticsFinder =
          variant == AppButtonVariant.highlight ? find.byType(FocusableActionDetector) : find.byType(TextButton);

      Widget button({required bool loading, VoidCallback? onTap}) => Center(
            child: AppButton(label: 'Salvar', variant: variant, loading: loading, onPressed: onTap),
          );

      testWidgets('should show one spinner, keep the width and ignore taps', (tester) async {
        var taps = 0;
        await pumpComponent(tester, button(loading: false, onTap: () => taps++), scroll: false);
        final idleWidth = tester.getSize(find.byType(AppButton)).width;

        await pumpComponent(tester, button(loading: true, onTap: () => taps++), scroll: false);
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(tester.getSize(find.byType(AppButton)).width, idleWidth);

        await tester.tap(find.byType(AppButton), warnIfMissed: false);
        await tester.pump();
        expect(taps, 0);
      });

      testWidgets('should keep full opacity, even without onPressed', (tester) async {
        await pumpComponent(tester, button(loading: true), scroll: false);
        await tester.pump(const Duration(seconds: 1));
        final opacities = tester
            .widgetList<Opacity>(find.descendant(of: find.byType(AppButton), matching: find.byType(Opacity)))
            .map((o) => o.opacity);
        expect(opacities.where((o) => o < 1), isEmpty);
        if (variant != AppButtonVariant.highlight) {
          final text = tester.widget<TextButton>(find.byType(TextButton));
          final bg = text.style!.backgroundColor!.resolve({WidgetState.disabled});
          expect(bg, isNot(AppTheme.light.colorScheme.onSurface.withValues(alpha: 0.12)));
        }
      });

      testWidgets('should report disabled semantics while loading and recover', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpComponent(tester, button(loading: true, onTap: () {}), scroll: false);
        await tester.pump(const Duration(seconds: 1));
        expect(
          tester.getSemantics(semanticsFinder),
          isSemantics(label: 'Salvar', value: 'Carregando', isEnabled: false),
        );

        var taps = 0;
        await pumpComponent(tester, button(loading: false, onTap: () => taps++), scroll: false);
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(CircularProgressIndicator), findsNothing);
        await tester.tap(find.byType(AppButton));
        await tester.pump();
        expect(taps, 1);
        handle.dispose();
      });
    });
  }
}
