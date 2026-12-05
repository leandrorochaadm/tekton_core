import 'package:flutter/widgets.dart';

import '../icons/app_icons.dart';
import 'tone.dart';

/// Kind of a message to the user: sets the icon and the color of banners and toasts.
enum AppFeedbackType { info, success, warning, error }

/// Color tone of a feedback [type]. Internal to the package: not exported by the barrel.
AppTone feedbackToneOf(AppFeedbackType type) => switch (type) {
      AppFeedbackType.info => AppTone.info,
      AppFeedbackType.success => AppTone.success,
      AppFeedbackType.warning => AppTone.warning,
      AppFeedbackType.error => AppTone.danger,
    };

/// Icon of a feedback [type]. Internal to the package: not exported by the barrel.
IconData feedbackIconOf(AppFeedbackType type) => switch (type) {
      AppFeedbackType.info => AppIcons.info.regular,
      AppFeedbackType.success => AppIcons.success.regular,
      AppFeedbackType.warning => AppIcons.warning.regular,
      AppFeedbackType.error => AppIcons.error.regular,
    };
