import 'package:cat_tinder/app/pages/breed_details/breed_information.dart';
import 'package:cat_tinder/state/measurement_units.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../internal/catalog_breed.dart';
import '../../../../internal/catalog_theme.dart';

Widget buildBreedInformationPlayground(BuildContext context) {
  final knobs = context.knobs;
  final full = knobs.boolean(
    label: 'Optional information provided',
    initialValue: true,
  );
  final units = knobs.object.dropdown(
    label: 'units',
    options: MeasurementUnits.values,
    initialOption: MeasurementUnits.metric,
    labelBuilder: (v) => v.name,
  );
  final width = knobs.double.slider(
    label: 'Preview width',
    initialValue: 640,
    min: 280,
    max: 1000,
  );
  return buildCatalogTheme(
    dark: knobs.boolean(label: 'Dark theme'),
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: SizedBox(
          width: width,
          child: BreedInformation(
            breed: catalogBreed(full: full),
            units: units,
          ),
        ),
      ),
    ),
  );
}
