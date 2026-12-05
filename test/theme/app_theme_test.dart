// Flutter 3.44 moved CupertinoPageTransitionsBuilder out of material.dart; before 3.44 this import is unused.
// ignore: unused_import, undefined_shown_name
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

void main() {
  void expectColors(ThemeData t, Map<String, Color> want) {
    final s = t.colorScheme;
    expect(s.primary, want['primary']);
    expect(s.onPrimary, want['onPrimary']);
    expect(s.secondary, want['secondary']);
    expect(s.onSecondary, want['onSecondary']);
    expect(s.surface, want['surface']);
    expect(s.onSurface, want['onSurface']);
    expect(s.onSurfaceVariant, want['onSurfaceVariant']);
    expect(s.outline, want['outline']);
    expect(s.error, want['error']);
    expect(t.scaffoldBackgroundColor, want['scaffold']);
  }

  test('light scheme uses the approved financial sober colors', () {
    final t = AppTheme.light;
    expect(t.colorScheme.brightness, Brightness.light);
    expectColors(t, {
      'primary': const Color(0xFF1B5E3B),
      'onPrimary': const Color(0xFFFFFFFF),
      'secondary': const Color(0xFFB8923A),
      'onSecondary': const Color(0xFF0F1F17),
      'surface': const Color(0xFFFFFFFF),
      'onSurface': const Color(0xFF0F1F17),
      'onSurfaceVariant': const Color(0xFF5A7265),
      'outline': const Color(0xFF779485),
      'error': const Color(0xFFD02A1E),
      'scaffold': const Color(0xFFF3F6F4),
    });
  });

  test('dark scheme uses the approved financial sober colors', () {
    final t = AppTheme.dark;
    expect(t.colorScheme.brightness, Brightness.dark);
    expectColors(t, {
      'primary': const Color(0xFF2EA065),
      'onPrimary': const Color(0xFF0C1712),
      'secondary': const Color(0xFFB8923A),
      'onSecondary': const Color(0xFF0C1712),
      'surface': const Color(0xFF16251D),
      'onSurface': const Color(0xFFF2F8F5),
      'onSurfaceVariant': const Color(0xFF769384),
      'outline': const Color(0xFF5D7769),
      'error': const Color(0xFFF1594E),
      'scaffold': const Color(0xFF0C1712),
    });
  });

  test('lightOf and darkOf build from the given palette', () {
    const c = TektonColors(
      primary: Color(0xFF112233),
      onPrimary: Color(0xFFFFFFFF),
      accent: Color(0xFF445566),
      onAccent: Color(0xFF000000),
      background: Color(0xFFABCDEF),
      surface: Color(0xFFFFFFFF),
      text: Color(0xFF000000),
      textMuted: Color(0xFF777777),
      border: Color(0xFF888888),
      error: Color(0xFFFF0000),
      success: Color(0xFF00FF00),
    );
    const palette = TektonPalette(light: c, dark: c);
    for (final t in [AppTheme.lightOf(palette), AppTheme.darkOf(palette)]) {
      expect(t.colorScheme.primary, c.primary);
      expect(t.scaffoldBackgroundColor, c.background);
    }
  });

  test('exposes the success color per mode', () {
    expect(
      AppTheme.light.extension<AppStatusColors>()!.success,
      const Color(0xFF247B48),
    );
    expect(
      AppTheme.dark.extension<AppStatusColors>()!.success,
      const Color(0xFF2EA05E),
    );
  });

  test('exposes the warning color per mode', () {
    expect(
      AppTheme.light.extension<AppStatusColors>()!.warning,
      const Color(0xFF9A6700),
    );
    expect(
      AppTheme.dark.extension<AppStatusColors>()!.warning,
      const Color(0xFFE0A93B),
    );
  });

  test('falls back to the default amber when the palette has no warning', () {
    const c = TektonColors(
      primary: Color(0xFF112233),
      onPrimary: Color(0xFFFFFFFF),
      accent: Color(0xFF445566),
      onAccent: Color(0xFF000000),
      background: Color(0xFFABCDEF),
      surface: Color(0xFFFFFFFF),
      text: Color(0xFF000000),
      textMuted: Color(0xFF777777),
      border: Color(0xFF888888),
      error: Color(0xFFFF0000),
      success: Color(0xFF00FF00),
    );
    const palette = TektonPalette(light: c, dark: c);
    expect(
      AppTheme.lightOf(palette).extension<AppStatusColors>()!.warning,
      AppStatusColors.fallbackWarningLight,
    );
    expect(
      AppTheme.darkOf(palette).extension<AppStatusColors>()!.warning,
      AppStatusColors.fallbackWarningDark,
    );
  });

  test('lerp blends the success color', () {
    const a =
        AppStatusColors(success: Color(0xFF000000), warning: Color(0xFF000000));
    const b =
        AppStatusColors(success: Color(0xFFFFFFFF), warning: Color(0xFFFFFFFF));
    expect(a.lerp(b, 0).success, a.success);
    expect(a.lerp(b, 1).success, b.success);
    expect(a.lerp(b, 0.5).success, Color.lerp(a.success, b.success, 0.5));
  });

  test('lerp with another extension type returns itself', () {
    const a =
        AppStatusColors(success: Color(0xFF000000), warning: Color(0xFF000000));
    expect(a.lerp(null, 0.5), same(a));
  });

  test('copyWith replaces only the given color', () {
    const a =
        AppStatusColors(success: Color(0xFF000000), warning: Color(0xFF000000));
    expect(a.copyWith().success, a.success);
    expect(
      a.copyWith(success: const Color(0xFF123456)).success,
      const Color(0xFF123456),
    );
  });

  testWidgets('context status reads the theme extension', (tester) async {
    late AppStatusColors status;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) {
            status = context.status;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(status.success, const Color(0xFF247B48));
  });

  testWidgets('context status falls back to the primary color', (tester) async {
    late AppStatusColors status;
    late Color primary;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(),
        home: Builder(
          builder: (context) {
            status = context.status;
            primary = context.colors.primary;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(status.success, primary);
  });

  test('lerp and copyWith carry the warning color', () {
    const a =
        AppStatusColors(success: Color(0xFF000000), warning: Color(0xFF000000));
    const b =
        AppStatusColors(success: Color(0xFF000000), warning: Color(0xFFFFFFFF));
    expect(a.lerp(b, 1).warning, b.warning);
    expect(
      a.copyWith(warning: const Color(0xFF123456)).warning,
      const Color(0xFF123456),
    );
  });

  test('registers the motion extension', () {
    expect(AppTheme.light.extension<AppMotion>(), isNotNull);
    expect(AppTheme.dark.extension<AppMotion>(), isNotNull);
  });

  test('every text style uses Manrope with tabular figures', () {
    for (final t in [AppTheme.light, AppTheme.dark]) {
      for (final tt in [t.textTheme, t.primaryTextTheme]) {
        final styles = [
          tt.displayLarge,
          tt.displayMedium,
          tt.displaySmall,
          tt.headlineLarge,
          tt.headlineMedium,
          tt.headlineSmall,
          tt.titleLarge,
          tt.titleMedium,
          tt.titleSmall,
          tt.bodyLarge,
          tt.bodyMedium,
          tt.bodySmall,
          tt.labelLarge,
          tt.labelMedium,
          tt.labelSmall,
        ];
        for (final s in styles) {
          expect(s!.fontFamily, 'packages/tekton_core/Manrope');
          expect(s.fontFeatures, contains(const FontFeature.tabularFigures()));
        }
      }
    }
  });

  test('keeps the padded tap target size', () {
    expect(AppTheme.light.materialTapTargetSize, MaterialTapTargetSize.padded);
    expect(AppTheme.dark.materialTapTargetSize, MaterialTapTargetSize.padded);
  });

  test('buttons use the shared padding and radius', () {
    const expectedShape = RoundedRectangleBorder(borderRadius: AppRadius.all);
    for (final t in [AppTheme.light, AppTheme.dark]) {
      final styles = [
        t.filledButtonTheme.style!,
        t.elevatedButtonTheme.style!,
        t.outlinedButtonTheme.style!,
        t.textButtonTheme.style!,
      ];
      for (final s in styles) {
        expect(s.padding!.resolve({}), AppInsets.button);
        expect(s.shape!.resolve({}), expectedShape);
      }
    }
  });

  test('inputs snackbars and chips use the shared radius', () {
    for (final t in [AppTheme.light, AppTheme.dark]) {
      final d = t.inputDecorationTheme;
      for (final b in [d.border, d.enabledBorder]) {
        final o = b! as OutlineInputBorder;
        expect(o.borderRadius, AppRadius.all);
        expect(o.borderSide.color, t.colorScheme.outline);
      }
      final f = d.focusedBorder! as OutlineInputBorder;
      expect(f.borderSide.color, t.colorScheme.primary);
      expect(f.borderSide.width, AppSizes.borderFocus);
      expect(
        t.snackBarTheme.shape,
        const RoundedRectangleBorder(borderRadius: AppRadius.all),
      );
      expect(t.chipTheme.shape, isA<StadiumBorder>());
    }
  });

  test('cards, dialogs and sheets use the approved surface', () {
    const surfaces = {
      Brightness.light: Color(0xFFFFFFFF),
      Brightness.dark: Color(0xFF16251D),
    };
    for (final t in [AppTheme.light, AppTheme.dark]) {
      final want = surfaces[t.brightness];
      expect(t.cardTheme.color, want);
      expect(t.dialogTheme.backgroundColor, want);
      expect(t.bottomSheetTheme.backgroundColor, want);
      expect(t.cardTheme.elevation, 1);
      final shape = t.cardTheme.shape! as RoundedRectangleBorder;
      expect(shape.side, BorderSide.none);
    }
  });

  test('app bar blends with the background', () {
    for (final t in [AppTheme.light, AppTheme.dark]) {
      expect(t.appBarTheme.backgroundColor, t.scaffoldBackgroundColor);
      expect(t.appBarTheme.surfaceTintColor, Colors.transparent);
    }
  });

  test('uses native page transitions', () {
    for (final t in [AppTheme.light, AppTheme.dark]) {
      final b = t.pageTransitionsTheme.builders;
      expect(b[TargetPlatform.iOS], isA<CupertinoPageTransitionsBuilder>());
      expect(
        b[TargetPlatform.android],
        isA<PredictiveBackPageTransitionsBuilder>(),
      );
    }
  });
}
