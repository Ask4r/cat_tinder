import 'package:flutter/material.dart';

import '../internal/selection_area.dart';
import '../internal/selection_foreground.dart';
import '../base/app_button.dart';

import '../../theme.dart';

/// Figma's Simple page header. Desktop and mobile share the same recipe.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.supportingText,
    this.onBack,
    this.actions = const [],
  });

  final String title;
  final String? supportingText;
  final VoidCallback? onBack;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final v = context.ui;
    final text = AppSelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: v.space(.5),
        children: [
          Semantics(
            header: true,
            child: SelectionForeground(
              child: Text(
                title,
                style: v.text.textXl.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          if (supportingText != null)
            SelectionForeground(
              child: Text(
                supportingText!,
                style: v.text.textMd.copyWith(color: v.colors.textTertiary),
              ),
            ),
        ],
      ),
    );
    final content = actions.isEmpty
        ? text
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: v.space(4),
            children: [
              Expanded(child: text),
              Wrap(
                spacing: v.space(3),
                runSpacing: v.space(3),
                children: actions,
              ),
            ],
          );
    if (onBack == null) return content;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: v.space(4),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton(
            hierarchy: AppButtonHierarchy.linkGray,
            size: AppButtonSize.xs,
            label: 'Back',
            icon: 'arrow-left',
            onPressed: onBack,
          ),
        ),
        content,
      ],
    );
  }
}
