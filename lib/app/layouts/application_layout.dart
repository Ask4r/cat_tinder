import 'package:flutter/material.dart';

import 'package:cat_tinder/ui/theme.dart';

// Application layout choices, not shared atomic UI measurements.
abstract final class ApplicationLayout {
  static const desktopBreakpoint = 768.0;
  static const maxWidth = 1280.0;

  // Short viewports should not reserve blank space above recovery feedback.
  static double statusMinHeight(BuildContext context, double preferred) =>
      MediaQuery.sizeOf(context).height < preferred ? 0 : preferred;

  static double containerPadding(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktopBreakpoint
      ? context.ui.space(8)
      : context.ui.space(4);
}

/// The desktop frame includes its 32px gutters in the 1280px maximum.
class ApplicationFrame extends StatelessWidget {
  const ApplicationFrame({super.key, required this.child, this.padding});
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: ApplicationLayout.maxWidth),
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding:
              padding ??
              EdgeInsets.symmetric(
                horizontal: ApplicationLayout.containerPadding(context),
              ),
          child: child,
        ),
      ),
    ),
  );
}
