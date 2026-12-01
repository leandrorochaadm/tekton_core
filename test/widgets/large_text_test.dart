import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

enum _Size { small, large }

Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(extensions: const [AppMotion()]),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: screen,
    ),
  );
}

void main() {
  Widget picker({required ValueChanged<_Size> onChanged}) => Scaffold(
        body: ChoicePicker<_Size>(
          options: _Size.values,
          selected: _Size.small,
          labelOf: (s) => switch (s) {
            _Size.small => 'Pequena',
            _Size.large => 'Grande',
          },
          onChanged: onChanged,
        ),
      );

  testWidgets('should show a segmented button at normal font', (tester) async {
    await pumpScreen(tester, picker(onChanged: (_) {}));
    expect(find.byType(SegmentedButton<_Size>), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
  });

  testWidgets('should switch to chips at 200% font', (tester) async {
    _Size? picked;
    await pumpScreen(
      tester,
      picker(onChanged: (s) => picked = s),
      textScale: 2,
    );
    expect(find.byType(SegmentedButton<_Size>), findsNothing);
    await tester.tap(find.text('Grande'));
    expect(picked, _Size.large);
  });

  testWidgets('should stack main and side at 200% font', (tester) async {
    const screen = Scaffold(
      body: StackOnLargeText(main: Text('ana@exemplo.com'), side: Text('A')),
    );
    await pumpScreen(tester, screen, textScale: 2);
    expect(find.byType(Column), findsWidgets);
    expect(
      tester.getTopLeft(find.text('A')).dy,
      greaterThan(tester.getTopLeft(find.text('ana@exemplo.com')).dy),
    );
  });

  testWidgets('should cap the title font scale at 1.5', (tester) async {
    await pumpScreen(
      tester,
      const Scaffold(body: ScreenTitle('Pedido confirmado')),
      textScale: 2,
    );
    final text = tester.widget<Text>(find.text('Pedido confirmado'));
    expect(text.textScaler!.scale(10), 15);
  });
}
