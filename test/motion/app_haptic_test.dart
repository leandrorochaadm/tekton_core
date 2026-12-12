import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/motion/app_haptic.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final expected = {
    AppHaptic.tap: 'HapticFeedbackType.lightImpact',
    AppHaptic.selection: 'HapticFeedbackType.selectionClick',
    AppHaptic.success: 'HapticFeedbackType.mediumImpact',
    AppHaptic.achievement: 'HapticFeedbackType.heavyImpact',
    AppHaptic.error: 'HapticFeedbackType.heavyImpact',
  };

  for (final entry in expected.entries) {
    test('${entry.key.name} should play ${entry.value}', () async {
      final calls = <Object?>[];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') calls.add(call.arguments);
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );

      await entry.key.play();

      expect(calls, [entry.value]);
    });
  }

  test('should map every value', () {
    expect(expected.keys, containsAll(AppHaptic.values));
  });
}
