import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum MeasurementUnits { metric, imperial }

final measurementUnitsProvider =
    NotifierProvider<MeasurementPreferences, MeasurementUnits>(
      MeasurementPreferences.new,
    );

class MeasurementPreferences extends Notifier<MeasurementUnits> {
  MeasurementPreferences({this.preferences});

  static const storageKey = 'measurementUnits';
  final SharedPreferencesWithCache? preferences;
  Future<void> _pendingSave = Future.value();

  @override
  MeasurementUnits build() {
    final saved = preferences?.getString(storageKey);
    return MeasurementUnits.values
            .where((value) => value.name == saved)
            .firstOrNull ??
        MeasurementUnits.metric;
  }

  Future<void> select(MeasurementUnits units) {
    state = units;
    _pendingSave = _pendingSave.then((_) async {
      try {
        await preferences?.setString(storageKey, units.name);
      } catch (error, stack) {
        log(
          'Could not save measurement preference',
          error: error,
          stackTrace: stack,
        );
      }
    });
    return _pendingSave;
  }
}
