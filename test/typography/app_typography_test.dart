import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

/// Family name -> {weight: asset path}, read from the `flutter: fonts:` section of pubspec.yaml.
Map<String, Map<int, String>> _declaredFonts() {
  final fonts = <String, Map<int, String>>{};
  String? family;
  String? asset;
  for (final line in File('pubspec.yaml').readAsLinesSync()) {
    final t = line.trim();
    if (t.startsWith('- family:')) {
      family = t.substring('- family:'.length).trim();
      fonts[family] = {};
    } else if (t.startsWith('- asset:')) {
      asset = t.substring('- asset:'.length).trim();
    } else if (t.startsWith('weight:') && family != null && asset != null) {
      fonts[family]![int.parse(t.substring('weight:'.length).trim())] = asset;
      asset = null;
    }
  }
  return fonts;
}

List<TextStyle> _styles(TextTheme t) => [
      t.displayLarge!,
      t.displayMedium!,
      t.displaySmall!,
      t.headlineLarge!,
      t.headlineMedium!,
      t.headlineSmall!,
      t.titleLarge!,
      t.titleMedium!,
      t.titleSmall!,
      t.bodyLarge!,
      t.bodyMedium!,
      t.bodySmall!,
      t.labelLarge!,
      t.labelMedium!,
      t.labelSmall!,
    ];

String _packaged(AppFontFamily f) => 'packages/tekton_core/${f.family}';

void main() {
  final colors = AppTheme.light.colorScheme;

  group('bundled fonts', () {
    final declared = _declaredFonts();

    for (final family in AppFontFamily.values) {
      test('${family.name} declares 400, 500 and 600 with files on disk', () {
        final weights = declared[family.family];
        expect(
          weights,
          isNotNull,
          reason: '${family.family} missing in pubspec.yaml',
        );
        expect(weights!.keys, containsAll(<int>[400, 500, 600]));
        for (final path in weights.values) {
          expect(File(path).existsSync(), isTrue, reason: path);
          expect(File(path).lengthSync(), greaterThan(10000), reason: path);
        }
        final dir = File(weights[400]!).parent.path;
        expect(
          File('$dir/OFL.txt').existsSync(),
          isTrue,
          reason: '$dir/OFL.txt',
        );
      });
    }

    test('only Manrope keeps a weight above 600', () {
      for (final entry in declared.entries) {
        if (entry.key == AppFontFamily.manrope.family) continue;
        expect(
          entry.value.keys.every((w) => w <= 600),
          isTrue,
          reason: entry.key,
        );
      }
    });
  });

  group('AppTypography.textTheme', () {
    for (final pairing in AppFontPairing.values) {
      final label = '${pairing.heading.name}/${pairing.body.name}';

      test('$label uses only weights up to 600', () {
        final theme = AppTypography.textTheme(pairing: pairing, colors: colors);
        for (final s in _styles(theme)) {
          expect(
            s.fontWeight!.value,
            lessThanOrEqualTo(AppTypography.maxWeight.value),
          );
          expect(s.fontWeight!.value, greaterThanOrEqualTo(400));
        }
      });

      test('$label applies heading and body faces from the package', () {
        final t = AppTypography.textTheme(pairing: pairing, colors: colors);
        expect(t.displayLarge!.fontFamily, _packaged(pairing.heading));
        expect(t.titleLarge!.fontFamily, _packaged(pairing.heading));
        expect(t.titleMedium!.fontFamily, _packaged(pairing.body));
        expect(t.bodyMedium!.fontFamily, _packaged(pairing.body));
        expect(t.labelLarge!.fontFamily, _packaged(pairing.body));
      });

      test('$label has no positive tracking and negative only on display', () {
        final t = AppTypography.textTheme(pairing: pairing, colors: colors);
        final display = [t.displayLarge!, t.displayMedium!, t.displaySmall!];
        for (final s in _styles(t)) {
          expect(s.letterSpacing, lessThanOrEqualTo(0));
          if (!display.contains(s)) expect(s.letterSpacing, 0);
        }
        for (final s in display) {
          expect(s.letterSpacing, lessThan(0));
        }
      });
    }

    test('sizes shrink from display to label', () {
      final t = AppTypography.textTheme(
        pairing: AppFontPairing.precise,
        colors: colors,
      );
      expect(t.displayLarge!.fontSize, greaterThan(t.displaySmall!.fontSize!));
      expect(t.displaySmall!.fontSize, greaterThan(t.headlineLarge!.fontSize!));
      expect(t.headlineSmall!.fontSize, greaterThan(t.titleLarge!.fontSize!));
      expect(t.titleLarge!.fontSize, greaterThan(t.bodyLarge!.fontSize!));
      expect(t.bodyMedium!.fontSize, greaterThan(t.labelSmall!.fontSize!));
    });

    test('serif body line height is at least the sans one', () {
      final serif = AppTypography.textTheme(
        pairing: AppFontPairing.literary,
        colors: colors,
      );
      final sans = AppTypography.textTheme(
        pairing: AppFontPairing.precise,
        colors: colors,
      );
      expect(
        serif.bodyLarge!.height,
        greaterThanOrEqualTo(sans.bodyLarge!.height!),
      );
      expect(
        serif.bodyMedium!.height,
        greaterThanOrEqualTo(sans.bodyMedium!.height!),
      );
      expect(
        serif.bodySmall!.height,
        greaterThanOrEqualTo(sans.bodySmall!.height!),
      );
    });

    test('colors come from the scheme', () {
      final t =
          AppTypography.textTheme(pairing: AppFontPairing.warm, colors: colors);
      expect(t.bodyLarge!.color, colors.onSurface);
      expect(t.bodySmall!.color, colors.onSurfaceVariant);
    });

    test('figures uses the numbers face with tabular figures', () {
      final s = AppTypography.figures(
        const TextStyle(fontSize: 20),
        AppFontPairing.precise,
      );
      expect(s.fontFamily, _packaged(AppFontFamily.ibmPlexMono));
      expect(s.fontFeatures, contains(const FontFeature.tabularFigures()));
      expect(s.fontSize, 20);
      final fallback =
          AppTypography.figures(const TextStyle(), AppFontPairing.warm);
      expect(fallback.fontFamily, _packaged(AppFontFamily.figtree));
    });
  });

  group('AppTheme with fontPairing', () {
    test('default theme is unchanged: Manrope, tabular, no font extension', () {
      for (final t in [AppTheme.light, AppTheme.dark]) {
        expect(
          t.textTheme.bodyMedium!.fontFamily,
          'packages/tekton_core/Manrope',
        );
        expect(
          t.textTheme.displayLarge!.fontFamily,
          'packages/tekton_core/Manrope',
        );
        expect(
          t.textTheme.bodyMedium!.fontFeatures,
          contains(const FontFeature.tabularFigures()),
        );
        expect(t.extension<AppFontTheme>(), isNull);
      }
      final again = AppTheme.lightOf(TektonPalette.financialSober);
      expect(again.textTheme, AppTheme.light.textTheme);
    });

    test('a pairing drives the text themes and the extension', () {
      final t = AppTheme.darkOf(
        TektonPalette.financialSober,
        fontPairing: AppFontPairing.editorial,
      );
      expect(
        t.textTheme.headlineMedium!.fontFamily,
        _packaged(AppFontFamily.bricolageGrotesque),
      );
      expect(
        t.textTheme.bodyMedium!.fontFamily,
        _packaged(AppFontFamily.literata),
      );
      expect(t.textTheme.bodyMedium!.color, t.colorScheme.onSurface);
      expect(t.primaryTextTheme.bodyMedium!.color, t.colorScheme.onPrimary);
      expect(t.extension<AppFontTheme>()!.pairing, AppFontPairing.editorial);
    });

    testWidgets('context.figures follows the theme pairing', (tester) async {
      late TextStyle withPairing;
      late TextStyle withoutPairing;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightOf(
            TektonPalette.financialSober,
            fontPairing: AppFontPairing.institutional,
          ),
          home: Builder(
            builder: (context) {
              withPairing = context.figures(const TextStyle());
              return Theme(
                data: AppTheme.light,
                child: Builder(
                  builder: (inner) {
                    withoutPairing = inner.figures(const TextStyle());
                    return const SizedBox();
                  },
                ),
              );
            },
          ),
        ),
      );
      expect(withPairing.fontFamily, _packaged(AppFontFamily.ibmPlexMono));
      expect(
        withoutPairing.fontFamily,
        _packaged(AppFontPairing.technical.figures),
      );
    });

    test('font extension lerps by switching halfway', () {
      const a = AppFontTheme(pairing: AppFontPairing.warm);
      const b = AppFontTheme(pairing: AppFontPairing.precise);
      expect(a.lerp(b, 0.4).pairing, AppFontPairing.warm);
      expect(a.lerp(b, 0.6).pairing, AppFontPairing.precise);
      expect(a.lerp(null, 0.6), a);
      expect(a.copyWith().pairing, AppFontPairing.warm);
      expect(
        a.copyWith(pairing: AppFontPairing.friendly).pairing,
        AppFontPairing.friendly,
      );
    });
  });
}
