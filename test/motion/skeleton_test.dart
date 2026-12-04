import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/motion.dart';

import 'motion_test_utils.dart';

void main() {
  const blocks = Skeleton(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SkeletonBox(width: 200),
        SizedBox(height: 8),
        SkeletonBox(width: 120, height: 12),
      ],
    ),
  );

  testWidgets('should give SkeletonBox a default height and radius', (
    tester,
  ) async {
    await pumpMotion(tester, const SkeletonBox(width: 100));
    expect(tester.getSize(find.byType(SkeletonBox)), const Size(100, 16));
    final box = tester.widget<Container>(find.byType(Container));
    final decoration = box.decoration! as BoxDecoration;
    expect(decoration.borderRadius, BorderRadius.circular(8));
  });

  testWidgets('should shimmer while loading', (tester) async {
    await pumpMotion(tester, blocks);
    expect(find.byType(ShaderMask), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(tester.hasRunningAnimations, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('should be announced as loading', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMotion(tester, blocks);
    expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('should show the child as is when disabled', (tester) async {
    await pumpMotion(
      tester,
      const Skeleton(enabled: false, child: Text('Pronto')),
    );
    expect(find.byType(ShaderMask), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('Pronto'), findsOneWidget);
  });

  testWidgets('should stay still under reduce motion', (tester) async {
    await pumpMotion(tester, blocks, reduceMotion: true);
    await expectSettledAtOnce(tester);
    expect(find.byType(ShaderMask), findsNothing);
    expect(find.byType(SkeletonBox), findsNWidgets(2));
  });
}
