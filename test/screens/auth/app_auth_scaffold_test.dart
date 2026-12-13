import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/tekton_core.dart';

import '../screen_test_utils.dart';

const _logo = SizedBox(key: Key('logo'), width: 200, height: 200);
const _background = SizedBox.expand(key: Key('background'));
const _header = Text('Cabeçalho');
const _footer = Text('Rodapé');

Widget _body() => AppButton(label: 'Continuar', onPressed: () {}, expand: true);

double _logoHeight(WidgetTester tester) => tester
    .getSize(
      find
          .ancestor(
            of: find.byKey(const Key('logo')),
            matching: find.byType(AnimatedContainer),
          )
          .first,
    )
    .height;

Finder _veil() {
  final color = AppTheme.lightOf(TektonPalette.financialSober)
      .colorScheme
      .scrim
      .withValues(alpha: AppOpacity.veil);
  return find.byWidgetPredicate(
    (w) => w is ColoredBox && w.color == color,
  );
}

Finder _surface() {
  final color =
      AppTheme.lightOf(TektonPalette.financialSober).colorScheme.surface;
  return find.byWidgetPredicate((w) {
    if (w is! DecoratedBox) return false;
    final decoration = w.decoration;
    return decoration is BoxDecoration &&
        decoration.color == color &&
        decoration.borderRadius == AppRadius.all;
  });
}

Future<void> _pushScaffold(WidgetTester tester, {VoidCallback? onBack}) async {
  await pumpScreen(
    tester,
    Builder(
      builder: (context) => Scaffold(
        body: AppButton(
          label: 'Abrir',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => AppAuthScaffold(
                  showBack: true,
                  onBack: onBack,
                  title: 'Entrar',
                  body: _body(),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
  await tester.tap(find.text('Abrir'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('should pop when back is tapped without onBack', (tester) async {
    await _pushScaffold(tester);

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();

    expect(find.text('Abrir'), findsOneWidget);
    expect(find.text('Entrar'), findsNothing);
  });

  testWidgets('should call onBack when back is tapped', (tester) async {
    var calls = 0;
    await _pushScaffold(tester, onBack: () => calls++);

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();

    expect(calls, 1);
    expect(find.text('Entrar'), findsOneWidget);
  });

  testWidgets('should hide back button by default', (tester) async {
    await pumpScreen(tester, AppAuthScaffold(body: _body()));
    await tester.pumpAndSettle();

    expect(find.byType(AppIconButton), findsNothing);
  });

  testWidgets('should place header above logo and footer below body',
      (tester) async {
    await pumpScreen(
      tester,
      AppAuthScaffold(
        header: _header,
        logo: _logo,
        body: _body(),
        footer: _footer,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.byWidget(_header)).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('logo'))).dy),
    );
    expect(
      tester.getTopLeft(find.byWidget(_footer)).dy,
      greaterThan(tester.getBottomLeft(find.byType(AppButton)).dy),
    );
  });

  testWidgets('should draw veil and surface when background is given',
      (tester) async {
    await pumpScreen(
      tester,
      AppAuthScaffold(background: _background, body: _body()),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('background')), findsOneWidget);
    expect(_veil(), findsOneWidget);
    expect(_surface(), findsOneWidget);
  });

  testWidgets('should not draw veil when background is null', (tester) async {
    await pumpScreen(tester, AppAuthScaffold(body: _body()));
    await tester.pumpAndSettle();

    expect(_veil(), findsNothing);
    expect(_surface(), findsNothing);
  });

  testWidgets('should show only the title when logo and background are null',
      (tester) async {
    await pumpScreen(tester, AppAuthScaffold(title: 'Entrar', body: _body()));
    await tester.pumpAndSettle();

    expect(find.text('Entrar'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    expect(find.byType(FittedBox), findsNothing);
  });

  testWidgets('should show subtitle below title', (tester) async {
    await pumpScreen(
      tester,
      AppAuthScaffold(
        title: 'Entrar',
        subtitle: 'Use seu e-mail',
        body: _body(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Use seu e-mail')).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.text('Entrar')).dy),
    );
  });

  testWidgets('should shrink logo when keyboard is open', (tester) async {
    await pumpScreen(tester, AppAuthScaffold(logo: _logo, body: _body()));
    await tester.pumpAndSettle();
    expect(_logoHeight(tester), AppSizes.logoLarge);

    tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
    await tester.pumpAndSettle();

    expect(_logoHeight(tester), AppSizes.logoSmall);
    expect(
      tester.getBottomLeft(find.byType(AppButton)).dy,
      lessThanOrEqualTo(844 - 300),
    );
  });

  testWidgets('should limit form width to formMaxWidth', (tester) async {
    await pumpScreen(tester, AppAuthScaffold(body: _body()));
    tester.view.physicalSize = const Size(1024 * 3, 844 * 3);
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.byType(AppButton)).width,
      AppSizes.formMaxWidth,
    );
    expect(tester.getCenter(find.byType(AppButton)).dx, 512);
  });

  testWidgets('should scroll when body is taller than the screen',
      (tester) async {
    await pumpScreen(
      tester,
      const AppAuthScaffold(body: SizedBox(height: 2000)),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('should render with both palettes at 2.0 text scale',
      (tester) async {
    Widget build() => AppAuthScaffold(
          showBack: true,
          header: _header,
          logo: _logo,
          background: _background,
          title: 'Entrar',
          subtitle: 'Use seu e-mail',
          body: _body(),
          footer: _footer,
        );

    await expectScreenEverywhere(tester, build);

    for (final palette in [TektonPalette.financialSober, altPalette]) {
      for (final brightness in Brightness.values) {
        await pumpScreen(
          tester,
          build(),
          palette: palette,
          brightness: brightness,
        );
        await tester.pumpAndSettle();
        expectPrimaryFromTheme(tester, palette, brightness);
      }
    }
  });

  testWidgets('should not animate when reduce motion is on', (tester) async {
    await pumpScreen(
      tester,
      AppAuthScaffold(logo: _logo, title: 'Entrar', body: _body()),
      reduceMotion: true,
    );
    await tester.pump();

    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('should enter logo, title, subtitle, form and footer in cascade',
      (tester) async {
    await pumpScreen(
      tester,
      AppAuthScaffold(
        logo: _logo,
        title: 'Entrar',
        subtitle: 'Use o seu e-mail',
        body: _body(),
        footer: _footer,
      ),
    );

    expect(find.byType(StaggeredEntrance), findsNWidgets(5));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('should show everything at once under reduce motion',
      (tester) async {
    await pumpScreen(
      tester,
      AppAuthScaffold(title: 'Entrar', body: _body(), footer: _footer),
      reduceMotion: true,
    );
    await tester.pump();

    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('Entrar'), findsOneWidget);
  });
}
