import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/craft/craft.dart';
import 'package:tekton_core/src/theme/app_theme.dart';
import 'package:tekton_core/src/theme/tokens.dart';

Future<void> pumpIn(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: brightness == Brightness.light ? AppTheme.light : AppTheme.dark,
        home: Scaffold(body: Center(child: child)),
      ),
    );

void main() {
  group('AppRadius.nested', () {
    test('should subtract the padding from the outer radius', () {
      expect(AppRadius.nested(20, 8), 12);
      expect(AppRadius.nested(24, 12), 12);
    });

    test('should floor the inner radius at nestedMin', () {
      expect(AppRadius.nested(12, 12), AppRadius.nestedMin);
      expect(AppRadius.nested(8, 16), AppRadius.nestedMin);
    });
  });

  group('NestedSurface', () {
    test('should keep the theme radius inside by default', () {
      expect(NestedSurface.outerRadiusFor(AppSpacing.s8), 20);
      expect(NestedSurface.innerRadiusFor(AppSpacing.s8), AppRadius.standard);
      expect(NestedSurface.innerRadiusFor(AppSpacing.s8, radius: 16), 8);
    });

    testWidgets('should hand the concentric radius to the builder',
        (tester) async {
      BorderRadius? inner;
      await pumpIn(
        tester,
        NestedSurface.builder(
          padding: AppSpacing.s12,
          radius: 24,
          builder: (context, radius) {
            inner = radius;
            return const SizedBox(width: 40, height: 40);
          },
        ),
      );
      expect(inner, BorderRadius.circular(12));
    });

    testWidgets('should clip the child to the inner radius', (tester) async {
      await pumpIn(
        tester,
        const NestedSurface(child: SizedBox(width: 40, height: 40)),
      );
      final clip = tester.widget<ClipRRect>(find.byType(ClipRRect));
      expect(clip.borderRadius, BorderRadius.circular(AppRadius.standard));
    });
  });

  group('TabularText', () {
    test('should add tabular figures and keep other features', () {
      const style = TextStyle(fontFeatures: [FontFeature.slashedZero()]);
      expect(style.tabular.fontFeatures, [
        const FontFeature.slashedZero(),
        const FontFeature.tabularFigures(),
      ]);
    });

    test('should not add the feature twice', () {
      const style = TextStyle();
      expect(style.tabular.tabular.fontFeatures, hasLength(1));
    });
  });

  group('ImageOutline', () {
    test('should use the theme text color at 10%', () {
      for (final scheme in [
        AppTheme.light.colorScheme,
        AppTheme.dark.colorScheme,
      ]) {
        final color = ImageOutline.colorFor(scheme);
        expect(color.a, closeTo(0.1, 1e-6));
        expect(
          color.withValues(alpha: 1),
          scheme.onSurface.withValues(alpha: 1),
        );
      }
    });

    for (final brightness in Brightness.values) {
      testWidgets('should draw the outline color in ${brightness.name} mode',
          (tester) async {
        await pumpIn(
          tester,
          const ImageOutline(
            radius: AppRadius.all,
            child: SizedBox(width: 80, height: 80),
          ),
          brightness: brightness,
        );
        final box = tester.widget<DecoratedBox>(
          find.descendant(
            of: find.byType(ImageOutline),
            matching: find.byType(DecoratedBox),
          ),
        );
        final border = (box.decoration as BoxDecoration).border! as Border;
        expect(
          border.top.color,
          ImageOutline.colorFor(_themeOf(brightness).colorScheme),
        );
        expect(border.top.width, AppSizes.imageOutline);
        expect(tester.getSize(find.byType(ImageOutline)), const Size(80, 80));
      });
    }
  });

  group('ExpandedHitArea', () {
    testWidgets('should accept taps around a small control without growing it',
        (tester) async {
      var taps = 0;
      await pumpIn(
        tester,
        ExpandedHitArea(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps++,
            child: const SizedBox(width: 20, height: 20),
          ),
        ),
      );
      final finder = find.byType(ExpandedHitArea);
      expect(tester.getSize(finder), const Size(20, 20));

      final center = tester.getCenter(finder);
      // 23 px from the center is outside the 20 px child but inside the 48 px area.
      await tester.tapAt(center + const Offset(23, 0));
      await tester.tapAt(center + const Offset(0, -23));
      expect(taps, 2);

      await tester.tapAt(center + const Offset(26, 0));
      expect(taps, 2);
    });

    testWidgets('should cover at least 48 x 48', (tester) async {
      await pumpIn(
        tester,
        ExpandedHitArea(
          child: GestureDetector(
            onTap: () {},
            child: const SizedBox(width: 20, height: 20),
          ),
        ),
      );
      final render = tester.renderObject<RenderExpandedHitArea>(
        find.byType(ExpandedHitArea),
      );
      expect(render.hitRect.width, greaterThanOrEqualTo(AppSizes.touchTarget));
      expect(render.hitRect.height, greaterThanOrEqualTo(AppSizes.touchTarget));
    });
  });

  group('AppShadows', () {
    for (final brightness in Brightness.values) {
      test('should take every color from the scheme in ${brightness.name} mode',
          () {
        final scheme = ColorScheme.fromSeed(
          seedColor: const Color(0xFF336699),
          brightness: brightness,
        );
        final allowed = {
          scheme.shadow.withValues(alpha: 1),
          scheme.onSurface.withValues(alpha: 1),
        };
        for (final shadow in [
          ...AppShadows.soft(scheme),
          ...AppShadows.raised(scheme),
        ]) {
          expect(allowed, contains(shadow.color.withValues(alpha: 1)));
          expect(shadow.color.a, lessThan(0.5));
        }
      });
    }

    test('should keep dark mode to a ring for resting depth', () {
      expect(AppShadows.soft(AppTheme.dark.colorScheme), hasLength(1));
    });
  });

  group('Hairline', () {
    test('should take the text color at 6 to 10%', () {
      const text = Color(0xFF0F1F17);
      expect(Hairline.from(text).a, closeTo(0.08, 0.01));
      expect(Hairline.from(text, opacity: 0.5).a, closeTo(0.10, 0.01));
      expect(Hairline.from(text, opacity: 0).a, closeTo(0.06, 0.01));
      expect(Hairline.from(text).r, text.r);
    });

    testWidgets('should follow the theme text color', (tester) async {
      await pumpIn(
        tester,
        const HairlineDivider(),
        brightness: Brightness.dark,
      );
      final box = tester.widget<ColoredBox>(
        find.descendant(
          of: find.byType(HairlineDivider),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(
        box.color,
        Hairline.from(AppTheme.dark.colorScheme.onSurface),
      );
    });
  });
}

ThemeData _themeOf(Brightness brightness) =>
    brightness == Brightness.light ? AppTheme.light : AppTheme.dark;
