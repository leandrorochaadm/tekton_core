import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

const _content = Key('content');

Future<void> _pump(
  WidgetTester tester,
  Size size, {
  Widget child = const SizedBox.expand(key: _content),
  bool enabled = true,
  double? maxWidth,
  ColorScheme scheme = const ColorScheme.light(),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(colorScheme: scheme),
      home: AppWidthFrame(enabled: enabled, maxWidth: maxWidth ?? AppSizes.appMaxWidth, child: child),
    ),
  );
}

double _contentWidth(WidgetTester tester) => tester.getSize(find.byKey(_content)).width;

Finder get _background =>
    find.byWidgetPredicate((w) => w is DecoratedBox && (w.decoration as BoxDecoration).gradient != null);

LinearGradient _gradient(WidgetTester tester) =>
    (tester.widget<DecoratedBox>(_background).decoration as BoxDecoration).gradient! as LinearGradient;

class _Counter extends StatefulWidget {
  const _Counter();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int taps = 0;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => setState(() => taps++),
        child: SizedBox.expand(child: Text('taps $taps')),
      );
}

void main() {
  testWidgets('wide screen: content is limited to the max width, over a gradient', (tester) async {
    await _pump(tester, const Size(1400, 900));
    expect(_contentWidth(tester), AppSizes.appMaxWidth);
    expect(tester.getSize(find.byKey(_content)).height, 900);
    expect(_background, findsOneWidget);
  });

  testWidgets('phone screen: content keeps the full width, no gradient', (tester) async {
    await _pump(tester, const Size(390, 800));
    expect(_contentWidth(tester), 390);
    expect(_background, findsNothing);
  });

  testWidgets('limit: exactly the max width is not framed, one pixel more is', (tester) async {
    await _pump(tester, const Size(AppSizes.appMaxWidth, 800));
    expect(_background, findsNothing);
    await _pump(tester, const Size(AppSizes.appMaxWidth + 1, 800));
    expect(_background, findsOneWidget);
    expect(_contentWidth(tester), AppSizes.appMaxWidth);
  });

  testWidgets('custom max width is honored', (tester) async {
    await _pump(tester, const Size(900, 800), maxWidth: 500);
    expect(_contentWidth(tester), 500);
  });

  testWidgets('disabled (and the default outside the web): content keeps the full width', (tester) async {
    await _pump(tester, const Size(1400, 900), enabled: false);
    expect(_contentWidth(tester), 1400);
    expect(_background, findsNothing);
  });

  testWidgets('the child sees the column width in MediaQuery', (tester) async {
    late Size seen;
    await _pump(
      tester,
      const Size(1400, 900),
      child: Builder(
        builder: (context) {
          seen = MediaQuery.sizeOf(context);
          return const SizedBox.expand();
        },
      ),
    );
    expect(seen, const Size(AppSizes.appMaxWidth, 900));
  });

  testWidgets('the app keeps its state when the window crosses the limit', (tester) async {
    await _pump(tester, const Size(390, 800), child: const _Counter());
    await tester.tap(find.byType(_Counter));
    await tester.pump();
    expect(find.text('taps 1'), findsOneWidget);

    tester.view.physicalSize = const Size(1400, 900);
    await tester.pump();
    expect(_background, findsOneWidget);
    expect(find.text('taps 1'), findsOneWidget);

    tester.view.physicalSize = const Size(390, 800);
    await tester.pump();
    expect(find.text('taps 1'), findsOneWidget);
  });

  testWidgets('light theme: light next to the column, dark brand tone at the edges, same on both sides', (
    tester,
  ) async {
    const scheme = ColorScheme.light(primary: Color(0xFF1B4FA0));
    await _pump(tester, const Size(1400, 900), scheme: scheme);
    final gradient = _gradient(tester);
    final light = Color.lerp(scheme.surface, scheme.primary, 0.22);
    final dark = Color.lerp(scheme.scrim, scheme.primary, 0.55);
    expect(gradient.colors, [dark, light, light, dark]);
    const columnStart = (1400 - AppSizes.appMaxWidth) / 2 / 1400;
    expect(gradient.stops, [0, columnStart, 1 - columnStart, 1]);
  });

  testWidgets('dark theme: lighter tones and near-black edges', (tester) async {
    const scheme = ColorScheme.dark(primary: Color(0xFF1B4FA0));
    await _pump(tester, const Size(1400, 900), scheme: scheme);
    final gradient = _gradient(tester);
    final light = Color.lerp(scheme.surface, scheme.primary, 0.35);
    expect(gradient.colors, [scheme.scrim, light, light, scheme.scrim]);
  });

  testWidgets('the column casts a soft shadow only when framed', (tester) async {
    bool hasShadow() => tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .any((w) => (w.decoration as BoxDecoration).boxShadow?.isNotEmpty ?? false);
    await _pump(tester, const Size(1400, 900));
    expect(hasShadow(), isTrue);
    await _pump(tester, const Size(390, 800));
    expect(hasShadow(), isFalse);
  });

  testWidgets('nothing animates, so the app can go idle', (tester) async {
    await _pump(tester, const Size(1400, 900));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });
}
