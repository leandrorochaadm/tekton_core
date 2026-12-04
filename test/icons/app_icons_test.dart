import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import 'app_icons_catalog.dart';

void main() {
  test('should cover at least 200 concepts', () {
    expect(allAppIcons.length, greaterThanOrEqualTo(200));
  });

  test('should give every concept a fill distinct from its regular outline',
      () {
    for (final MapEntry(key: name, value: pair) in allAppIcons.entries) {
      expect(pair.regular, isNot(pair.fill), reason: name);
      expect(pair.regular.fontPackage, 'tekton_core', reason: name);
      expect(pair.regular.fontFamily, 'PhosphorRegular', reason: name);
      expect(pair.fill.fontFamily, 'PhosphorFill', reason: name);
      expect(pair.thin.fontFamily, 'PhosphorThin', reason: name);
      expect(pair.light.fontFamily, 'PhosphorLight', reason: name);
      expect(pair.bold.fontFamily, 'PhosphorBold', reason: name);
    }
  });

  test('should not map two concepts to the same glyph', () {
    final byGlyph = <int, String>{};
    for (final MapEntry(key: name, value: pair) in allAppIcons.entries) {
      final previous = byGlyph[pair.regular.codePoint];
      expect(previous, isNull, reason: '$name and $previous share a glyph');
      byGlyph[pair.regular.codePoint] = name;
    }
  });

  group('AppIconPair.of', () {
    const pair = AppIcons.home;

    test('should return the fill when active, whatever the weight', () {
      for (final weight in AppIconWeight.values) {
        expect(pair.of(active: true, weight: weight), pair.fill);
      }
    });

    test('should return the outline in the given weight when inactive', () {
      expect(pair.of(active: false), pair.regular);
      expect(pair.of(active: false, weight: AppIconWeight.thin), pair.thin);
      expect(pair.of(active: false, weight: AppIconWeight.light), pair.light);
      expect(pair.of(active: false, weight: AppIconWeight.bold), pair.bold);
    });
  });

  group('AppIconWeight.forText', () {
    test('should follow the text weight', () {
      expect(AppIconWeight.forText(FontWeight.w100), AppIconWeight.thin);
      expect(AppIconWeight.forText(FontWeight.w200), AppIconWeight.thin);
      expect(AppIconWeight.forText(FontWeight.w300), AppIconWeight.light);
      expect(AppIconWeight.forText(FontWeight.w400), AppIconWeight.regular);
      expect(AppIconWeight.forText(FontWeight.w500), AppIconWeight.regular);
      expect(AppIconWeight.forText(FontWeight.w600), AppIconWeight.bold);
      expect(AppIconWeight.forText(FontWeight.w700), AppIconWeight.bold);
    });

    test('should treat a missing weight as 400', () {
      expect(AppIconWeight.forText(null), AppIconWeight.regular);
    });
  });
}
