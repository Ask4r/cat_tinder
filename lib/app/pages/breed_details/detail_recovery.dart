import 'package:flutter/material.dart';

import 'package:cat_tinder/ui/theme.dart';
import 'package:cat_tinder/ui/widgets/application/empty_state.dart';
import 'package:cat_tinder/ui/widgets/base/app_button.dart';

import '../../layouts/application_layout.dart';

/// Shared presentation for the independent photograph and information retries.
class DetailRecovery extends StatelessWidget {
  const DetailRecovery({
    super.key,
    required this.title,
    required this.message,
    required this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final desktop =
        MediaQuery.sizeOf(context).width >= ApplicationLayout.desktopBreakpoint;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 544),
      child: Padding(
        padding: EdgeInsets.all(context.ui.space(4)),
        child: EmptyState(
          size: desktop ? EmptyStateSize.md : EmptyStateSize.sm,
          icon: 'alert-circle',
          title: title,
          message: message,
          actions: [
            Semantics(
              identifier: 'retry_button',
              child: AppButton(
                label: 'Try again',
                size: desktop ? AppButtonSize.md : AppButtonSize.sm,
                onPressed: onRetry,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
