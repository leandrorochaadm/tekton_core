import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekton_core/src/theme/app_motion.dart';

void main() {
  const motion = AppMotion();

  group('AppMotion defaults', () {
    test('should keep the legacy tokens working', () {
      expect(motion.fast, const Duration(milliseconds: 150));
      expect(motion.medium, const Duration(milliseconds: 250));
      expect(motion.slow, const Duration(milliseconds: 400));
      expect(motion.staggerInterval, const Duration(milliseconds: 40));
      expect(motion.staggerLimit, 8);
      expect(motion.standard, Curves.fastOutSlowIn);
    });

    test('should use the strong ease-out for enter', () {
      expect(motion.enter, const Cubic(0.23, 1, 0.32, 1));
      expect(motion.emphasized, motion.enter);
    });

    test('should expose the motion curves', () {
      expect(motion.move, const Cubic(0.77, 0, 0.175, 1));
      expect(motion.sheet, const Cubic(0.32, 0.72, 0, 1));
      expect(motion.swap, const Cubic(0.2, 0, 0, 1));
      expect(motion.exitCurve, Curves.easeOut);
    });

    test('should keep UI animations under 300 ms and sheets within 500 ms', () {
      for (final d in [motion.press, motion.fast, motion.exit, motion.medium]) {
        expect(d, lessThan(const Duration(milliseconds: 300)));
      }
      expect(motion.slow, lessThanOrEqualTo(const Duration(milliseconds: 500)));
    });

    test('should make exits faster than enters', () {
      expect(motion.exit, lessThan(motion.medium));
      expect(motion.press, lessThan(motion.fast));
    });

    test('should be playful: press to 0.92 and spring back over 300 ms', () {
      expect(motion.pressScale, 0.92);
      expect(motion.pressBack, const Duration(milliseconds: 300));
      expect(motion.pressBack, greaterThan(motion.press));
      expect(motion.pressRelease, AppMotion.playfulReleaseCurve);
    });

    test('should squash buttons: wider and clearly shorter', () {
      expect(motion.buttonPress, PressStyle.squash);
      expect(motion.pressSquashWidth, 1.06);
      expect(motion.pressSquashHeight, 0.88);
    });

    test('should overshoot more than the calm release', () {
      expect(
        motion.pressRelease.transform(0.5),
        greaterThan(const AppMotion.calm().pressRelease.transform(0.5)),
      );
    });

    test('should pop over 600 ms', () {
      expect(motion.pop, const Duration(milliseconds: 600));
    });

    test('should fill a hold-to-confirm in 1600 ms', () {
      expect(motion.hold, const Duration(milliseconds: 1600));
      expect(motion.copyWith(hold: Duration.zero).hold, Duration.zero);
    });

    test('should offer a bouncy spring (underdamped)', () {
      final s = motion.springBouncy;
      expect(s.damping * s.damping, lessThan(4 * s.mass * s.stiffness));
    });

    test('should spring back past 1.0 after a press', () {
      expect(motion.pressRelease.transform(0.7), greaterThan(1));
    });

    test('should use springs without bounce (critically damped)', () {
      for (final s in [motion.springSnappy, motion.springGentle]) {
        expect(s.damping * s.damping, closeTo(4 * s.mass * s.stiffness, 1e-6));
      }
      expect(
        motion.springSnappy.stiffness,
        greaterThan(motion.springGentle.stiffness),
      );
    });
  });

  group('AppMotion.calm', () {
    const calm = AppMotion.calm();

    test('should press subtly and come back fast with a small overshoot', () {
      expect(calm.pressScale, 0.96);
      expect(calm.pressBack, const Duration(milliseconds: 150));
      expect(calm.pressRelease, Curves.easeOutBack);
    });

    test('should squash buttons only a little', () {
      expect(calm.buttonPress, PressStyle.squash);
      expect(calm.pressSquashWidth, 1.02);
      expect(calm.pressSquashHeight, 0.96);
    });

    test('should keep every other token of the default', () {
      expect(calm.medium, motion.medium);
      expect(calm.enter, motion.enter);
      expect(calm.pop, motion.pop);
      expect(calm.springBouncy, motion.springBouncy);
    });
  });

  group('AppMotion.celebration', () {
    test('should default to 3 s', () {
      expect(motion.celebration, const Duration(seconds: 3));
    });

    test('should change only that field with copyWith', () {
      final copy = motion.copyWith(celebration: const Duration(seconds: 1));
      expect(copy.celebration, const Duration(seconds: 1));
      expect(copy.slow, motion.slow);
      expect(motion.copyWith().celebration, const Duration(seconds: 3));
    });

    test('should follow the same lerp rule as the other durations', () {
      final other = motion.copyWith(celebration: const Duration(seconds: 1));
      expect(motion.lerp(other, 0).celebration, const Duration(seconds: 3));
      expect(motion.lerp(other, 1).celebration, const Duration(seconds: 1));
    });
  });

  group('AppMotion.copyWith', () {
    test('should keep every field when nothing is passed', () {
      final copy = motion.copyWith();
      expect(copy.press, motion.press);
      expect(copy.exit, motion.exit);
      expect(copy.enter, motion.enter);
      expect(copy.sheet, motion.sheet);
      expect(copy.pressScale, motion.pressScale);
      expect(copy.pressRelease, motion.pressRelease);
      expect(copy.springGentle, motion.springGentle);
      expect(copy.pressBack, motion.pressBack);
      expect(copy.pop, motion.pop);
      expect(copy.springBouncy, motion.springBouncy);
      expect(copy.pressSquashWidth, motion.pressSquashWidth);
      expect(copy.pressSquashHeight, motion.pressSquashHeight);
      expect(copy.buttonPress, motion.buttonPress);
    });

    test('should override each new field', () {
      const spring = SpringDescription(mass: 1, stiffness: 100, damping: 20);
      final copy = motion.copyWith(
        press: Duration.zero,
        exit: const Duration(milliseconds: 90),
        emphasized: Curves.linear,
        move: Curves.linear,
        sheet: Curves.linear,
        exitCurve: Curves.linear,
        swap: Curves.linear,
        pressScale: 0.9,
        pressRelease: Curves.linear,
        springSnappy: spring,
        springGentle: spring,
        pressBack: const Duration(milliseconds: 99),
        pop: const Duration(milliseconds: 98),
        springBouncy: spring,
        pressSquashWidth: 1.1,
        pressSquashHeight: 0.85,
        buttonPress: PressStyle.shrink,
      );
      expect(copy.press, Duration.zero);
      expect(copy.exit, const Duration(milliseconds: 90));
      expect(copy.emphasized, Curves.linear);
      expect(copy.move, Curves.linear);
      expect(copy.sheet, Curves.linear);
      expect(copy.exitCurve, Curves.linear);
      expect(copy.swap, Curves.linear);
      expect(copy.pressScale, 0.9);
      expect(copy.pressRelease, Curves.linear);
      expect(copy.springSnappy, spring);
      expect(copy.springGentle, spring);
      expect(copy.pressBack, const Duration(milliseconds: 99));
      expect(copy.pop, const Duration(milliseconds: 98));
      expect(copy.springBouncy, spring);
      expect(copy.pressSquashWidth, 1.1);
      expect(copy.pressSquashHeight, 0.85);
      expect(copy.buttonPress, PressStyle.shrink);
      expect(copy.medium, motion.medium);
    });
  });

  test('should switch to the other theme halfway through lerp', () {
    final other = motion.copyWith(pressScale: 0.9);
    expect(motion.lerp(other, 0.4).pressScale, 0.92);
    expect(motion.lerp(other, 0.6).pressScale, 0.9);
  });

  testWidgets('should drop durations to zero under reduce motion', (
    tester,
  ) async {
    late Duration normal, reduced;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          normal = motionDuration(context, motion.medium);
          return MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Builder(
              builder: (context) {
                reduced = motionDuration(context, motion.medium);
                return const SizedBox();
              },
            ),
          );
        },
      ),
    );
    expect(normal, motion.medium);
    expect(reduced, Duration.zero);
  });

  group('AppMotion.ambient', () {
    test('should default to 3 cycles of 2400 ms', () {
      expect(motion.ambient, const Duration(milliseconds: 2400));
      expect(motion.ambientCycles, 3);
    });

    test('should change only the ambient tokens in copyWith', () {
      final copy = motion.copyWith(
        ambient: const Duration(seconds: 1),
        ambientCycles: 2,
      );
      expect(copy.ambient, const Duration(seconds: 1));
      expect(copy.ambientCycles, 2);
      expect(copy.celebration, motion.celebration);
      expect(motion.copyWith().ambient, motion.ambient);
      expect(motion.copyWith().ambientCycles, 3);
    });

    test('should switch to the other theme in lerp', () {
      final other = motion.copyWith(
        ambient: const Duration(seconds: 1),
        ambientCycles: 2,
      );
      expect(motion.lerp(other, 0).ambient, motion.ambient);
      expect(motion.lerp(other, 0).ambientCycles, 3);
      expect(motion.lerp(other, 1).ambient, const Duration(seconds: 1));
      expect(motion.lerp(other, 1).ambientCycles, 2);
    });
  });
}
