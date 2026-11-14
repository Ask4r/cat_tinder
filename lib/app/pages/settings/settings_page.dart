import 'package:flutter/material.dart';
import 'package:cat_tinder/ui/widgets/internal/selection_foreground.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cat_tinder/state/appearance.dart';
import 'package:cat_tinder/state/measurement_units.dart';
import 'package:cat_tinder/ui/widgets/application/horizontal_tabs.dart';
import 'package:cat_tinder/ui/theme.dart';
import 'package:cat_tinder/ui/widgets/application/page_header.dart';

import 'theme_selector.dart';
import 'settings_tab_fill.dart';

import '../../layouts/application_layout.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final variables = context.ui;
    final appearance = ref.watch(appearanceProvider);
    final supporting = variables.text.textSm.copyWith(
      color: variables.colors.textTertiary,
    );
    final selection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ThemeSelector(
          value: appearance,
          onChanged: (value) =>
              ref.read(appearanceProvider.notifier).select(value),
        ),
        SizedBox(height: variables.space(2)),
        SelectionArea(
          child: SelectionForeground(
            child: Text(
              'System follows your device’s appearance.\nChanges apply immediately.',
              style: supporting,
            ),
          ),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          title: 'Settings',
          supportingText: 'Make Cat tinder feel right for you.',
        ),
        SizedBox(height: variables.space(6)),
        const _SectionHeading(
          title: 'Appearance',
          text: 'Choose how the app looks on your device.',
        ),
        SizedBox(height: variables.space(6)),
        _PreferenceRow(
          label: const _PreferenceLabel(
            title: 'App theme',
            text: 'Select your preferred appearance.',
          ),
          selection: selection,
        ),
        SizedBox(height: variables.space(8)),
        const _SectionHeading(
          title: 'Measurements',
          text: 'Choose how breed measurements are displayed.',
        ),
        SizedBox(height: variables.space(6)),
        _PreferenceRow(
          label: const _PreferenceLabel(
            title: 'Measurement units',
            text: 'Choose units for breed measurements.',
          ),
          selection: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: variables.space(2),
            children: [
              HorizontalTabs<MeasurementUnits>(
                fillAnimationBuilder: animateSettingsTabFill,
                style: HorizontalTabsStyle.gray,
                value: ref.watch(measurementUnitsProvider),
                items: const [
                  TabItem(value: MeasurementUnits.metric, label: 'Metric'),
                  TabItem(value: MeasurementUnits.imperial, label: 'Imperial'),
                ],
                onChanged: (value) =>
                    ref.read(measurementUnitsProvider.notifier).select(value),
              ),
              SelectionArea(
                child: SelectionForeground(
                  child: Text(
                    'Metric uses kg and cm; imperial uses lb and in.\nIf your preferred units are unavailable, the supplied units are shown.',
                    style: supporting,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PreferenceLabel extends StatelessWidget {
  const _PreferenceLabel({required this.title, required this.text});
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: ui.space(1),
        children: [
          SelectionForeground(
            child: Text(
              title,
              style: ui.text.textSm.copyWith(
                fontWeight: FontWeight.w600,
                color: ui.colors.textSecondary,
              ),
            ),
          ),
          SelectionForeground(
            child: Text(
              text,
              style: ui.text.textSm.copyWith(color: ui.colors.textTertiary),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreferenceRow extends StatelessWidget {
  const _PreferenceRow({required this.label, required this.selection});
  final Widget label;
  final Widget selection;

  @override
  Widget build(BuildContext context) {
    final variables = context.ui;
    final desktop =
        MediaQuery.sizeOf(context).width >= ApplicationLayout.desktopBreakpoint;
    if (desktop && MediaQuery.textScalerOf(context).scale(14) <= 21) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: variables.space(8),
        children: [
          SizedBox(width: 280, child: label),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: selection,
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: variables.space(4),
      children: [label, selection],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.text});
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Container(
      padding: EdgeInsets.only(bottom: ui.space(5)),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: ui.colors.borderSecondary)),
      ),
      child: SelectionArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: ui.space(1),
          children: [
            Semantics(
              header: true,
              child: SelectionForeground(
                child: Text(
                  title,
                  style: ui.text.textLg.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            SelectionForeground(
              child: Text(
                text,
                style: ui.text.textSm.copyWith(color: ui.colors.textTertiary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
