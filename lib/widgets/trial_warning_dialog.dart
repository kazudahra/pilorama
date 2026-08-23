import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../localization/app_text.dart';

/// Sinov muddati tugashiga oz qolganda chiqadigan ogohlantirish oynasi.
Future<void> showTrialWarningDialog(BuildContext context, int daysLeft) {
  return showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.timer_outlined, color: AppColors.accent),
      title: Text(AppText.t(ctx, 'trialEndingSoonTitle')),
      content: Text(
        daysLeft <= 0
            ? AppText.t(ctx, 'trialEndsTodayBody')
            : '${AppText.t(ctx, 'trialEndingSoonBodyPrefix')} $daysLeft ${AppText.t(ctx, 'daysSuffix')}',
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(AppText.t(ctx, 'confirm')),
        ),
      ],
    ),
  );
}
