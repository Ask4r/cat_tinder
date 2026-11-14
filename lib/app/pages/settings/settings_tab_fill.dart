import 'package:flutter/material.dart';

import 'package:cat_tinder/ui/widgets/application/tab_button.dart';

/// Animate control state against live theme colors, without a second color tween.
Widget animateSettingsTabFill(
  BuildContext context,
  TabFillAnimation animation,
  Widget Function(Color color) paint, {
  bool waitForSelectionRipple = false,
}) {
  final waitForRipple =
      waitForSelectionRipple &&
      animation.selected &&
      !animation.mouseActivation;
  return TweenAnimationBuilder<double>(
    tween: Tween<double>(end: animation.focused ? 1 : 0),
    duration: animation.duration,
    builder: (context, focus, _) => TweenAnimationBuilder<double>(
      tween: Tween<double>(end: animation.selected ? 1 : 0),
      // Touch/keyboard selection is revealed once the native ink fills it.
      duration: waitForRipple && animation.duration != Duration.zero
          ? const Duration(milliseconds: 225)
          : animation.duration,
      curve: waitForRipple ? const Threshold(1) : Curves.linear,
      builder: (context, selection, _) => paint(
        Color.lerp(
          Color.lerp(
            animation.selectedColor.withValues(alpha: 0),
            animation.focusColor,
            focus,
          ),
          animation.selectedColor,
          selection,
        )!,
      ),
    ),
  );
}
