import 'package:flutter/services.dart';

/// The haptic map of the app: one kind of vibration per kind of moment, so the strength always matches
/// what happened.
///
/// Light feedback on every interaction, the strong one only for a real win or an important error. The
/// vibration is never the only signal, and it stays on under reduce motion (it does not move the screen).
/// On Android the strength depends a lot on the device: check on a real phone.
enum AppHaptic {
  /// An ordinary tap on a button, card or row.
  tap,

  /// A selection that changes: toggle, chip, segment, picker, slider step, tab.
  selection,

  /// An action that finished well: saved, sent, done.
  success,

  /// A real win: goal reached, streak, first time. Pair it with the confetti.
  achievement,

  /// An important error: the action did not go through.
  error;

  /// Plays this vibration (mobile only; the platform ignores it elsewhere).
  Future<void> play() => switch (this) {
        AppHaptic.tap => HapticFeedback.lightImpact(),
        AppHaptic.selection => HapticFeedback.selectionClick(),
        AppHaptic.success => HapticFeedback.mediumImpact(),
        AppHaptic.achievement => HapticFeedback.heavyImpact(),
        AppHaptic.error => HapticFeedback.heavyImpact(),
      };
}
