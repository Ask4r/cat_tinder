import 'package:flutter/material.dart';
import 'package:cat_tinder/ui/widgets/internal/selection_area.dart';
import 'package:cat_tinder/ui/widgets/internal/selection_foreground.dart';

import 'package:cat_tinder/api/breeds/breed.dart';
import 'package:cat_tinder/ui/theme.dart';
import 'package:cat_tinder/state/measurement_units.dart';

/// Full information hierarchy shared by detail entry contexts.
class BreedInformation extends StatelessWidget {
  const BreedInformation({super.key, required this.breed, required this.units});
  final Breed breed;
  final MeasurementUnits units;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final temperament =
        breed.temperament
            ?.split(',')
            .map((item) => item.trim())
            .where((item) => item.isNotEmpty)
            .toList() ??
        <String>[];
    final summary = temperament.take(2).join(', ').toLowerCase();
    final additional = _additionalInformation(breed, units);
    final ratings = <(String, int?)>[
      ('Adaptability', breed.adaptability),
      ('Affection', breed.affection),
      ('Cat friendly', breed.catFriendly),
      ('Dog friendly', breed.dogFriendly),
      ('Energy', breed.energy),
      ('Grooming', breed.grooming),
      ('Health issues', breed.healthIssues),
      ('Intelligence', breed.intelligence),
      ('Shedding', breed.shedding),
      ('Social needs', breed.socialNeeds),
      ('Stranger friendly', breed.strangerFriendly),
      ('Vocalisation', breed.vocalisation),
      ('Child friendly', breed.childFriendly),
    ].where((rating) => rating.$2 != null).toList();
    final facts = <(String, String?)>[
      ('Origin', breed.origin),
      ('Life span', breed.lifeSpan == null ? null : '${breed.lifeSpan} years'),
      ('Coat', breed.coat),
      (
        'Temperament',
        summary.isEmpty
            ? null
            : '${summary[0].toUpperCase()}${summary.substring(1)}',
      ),
    ];
    Widget divider() =>
        Divider(height: 1, thickness: 1, color: ui.colors.borderSecondary);
    return AppSelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ui.space(6),
        children: [
          SelectionForeground(
            child: Text(
              breed.description ?? 'Not provided',
              style: ui.text.textMd.copyWith(color: ui.colors.textTertiary),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final single = MediaQuery.textScalerOf(context).scale(16) > 24;
              final width = single
                  ? constraints.maxWidth
                  : (constraints.maxWidth - ui.space(6)) / 2;
              return Wrap(
                spacing: ui.space(6),
                runSpacing: ui.space(6),
                children: [
                  for (final fact in facts)
                    SizedBox(
                      width: width,
                      child: _Fact(label: fact.$1, value: fact.$2),
                    ),
                ],
              );
            },
          ),
          divider(),
          _Section(
            title: 'Personality',
            text: temperament.isEmpty ? null : temperament.join(' · '),
          ),
          divider(),
          _Section(title: 'History', text: breed.history),
          if (ratings.isNotEmpty) ...[
            divider(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ui.space(4),
              children: [
                _Heading('Care and companionship'),
                SelectionForeground(
                  child: Text(
                    'Breed ratings · 1 low, 5 high',
                    style: ui.text.textSm.copyWith(
                      color: ui.colors.textTertiary,
                    ),
                  ),
                ),
                for (final rating in ratings)
                  _Rating(label: rating.$1, value: rating.$2!),
              ],
            ),
          ],
          if (additional.isNotEmpty) ...[
            divider(),
            const _Heading('Additional information'),
            SelectionForeground(
              child: Text(
                additional.join('\n'),
                style: ui.text.textSm.copyWith(color: ui.colors.textTertiary),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

List<String> _additionalInformation(Breed breed, MeasurementUnits units) {
  final metric = units == MeasurementUnits.metric;
  String? measurement(
    String? metricValue,
    String? imperialValue,
    String metricUnit,
    String imperialUnit,
  ) {
    if (metric && metricValue != null || imperialValue == null) {
      return metricValue == null ? null : '$metricValue $metricUnit';
    }
    return '$imperialValue $imperialUnit';
  }

  final facts = <(String, String?)>[
    ('Alternative names', breed.alternativeNames),
    (
      'Weight',
      measurement(breed.weightMetric, breed.weightImperial, 'kg', 'lb'),
    ),
    (
      'Height',
      measurement(breed.heightMetric, breed.heightImperial, 'cm', 'in'),
    ),
    ('Bred for', breed.bredFor),
    ('Suited to', breed.perfectFor),
  ];
  final flags = <List<(String, bool?)>>[
    [
      ('Indoor breed', breed.indoor),
      ('Lap cat', breed.lap),
      ('Hypoallergenic', breed.hypoallergenic),
    ],
    [('Hairless', breed.hairless), ('Rare', breed.rare), ('Rex', breed.rex)],
    [('Natural', breed.natural), ('Experimental', breed.experimental)],
    [
      ('Short legs', breed.shortLegs),
      ('Suppressed tail', breed.suppressedTail),
    ],
  ];
  return [
    for (final (label, value) in facts)
      if (value != null) '$label: $value',
    ...flags
        .map(
          (group) => group
              .where((fact) => fact.$2 != null)
              .map((fact) => '${fact.$1}: ${fact.$2! ? 'Yes' : 'No'}')
              .join(' · '),
        )
        .where((line) => line.isNotEmpty),
  ];
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, this.value});
  final String label;
  final String? value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: context.ui.space(1.5),
    children: [
      SelectionForeground(
        child: Text(
          label,
          style: context.ui.text.textSm.copyWith(
            color: context.ui.colors.textTertiary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      SelectionForeground(
        child: Text(
          value ?? 'Not provided',
          style: context.ui.text.textMd.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: SelectionForeground(
      child: Text(
        text,
        style: context.ui.text.textLg.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, this.text});
  final String title;
  final String? text;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: context.ui.space(2),
    children: [
      _Heading(title),
      SelectionForeground(
        child: Text(
          text ?? 'Not provided',
          style: context.ui.text.textMd.copyWith(
            color: context.ui.colors.textTertiary,
          ),
        ),
      ),
    ],
  );
}

class _Rating extends StatelessWidget {
  const _Rating({required this.label, required this.value});
  final String label;
  final int value;
  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final score = value;
    return Semantics(
      label: '$label: $score out of 5, 1 low, 5 high',
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          spacing: ui.space(4),
          children: [
            Expanded(
              child: SelectionForeground(
                child: Text(
                  label,
                  style: ui.text.textSm.copyWith(
                    color: ui.colors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth * .6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: ui.space(4),
                children: [
                  Row(
                    spacing: ui.space(1),
                    children: [
                      for (var i = 0; i < 5; i++)
                        Container(
                          width: ui.space(3),
                          height: ui.space(1.5),
                          decoration: BoxDecoration(
                            color: i < score
                                ? ui.colors.bgBrandSolid
                                : ui.colors.bgTertiary,
                            borderRadius: BorderRadius.circular(
                              ui.space(1.5) / 2,
                            ),
                          ),
                        ),
                    ],
                  ),
                  Flexible(
                    child: SelectionForeground(
                      child: Text(
                        '$score/5',
                        style: ui.text.textSm.copyWith(
                          color: ui.colors.textTertiary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
