import 'package:cat_tinder/state/measurement_units.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('measurement choice applies immediately and the final choice survives restart', () async {
    final original = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = original);
    Future<ProviderContainer> session() async {
      final preferences = await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(
          allowList: {MeasurementPreferences.storageKey},
        ),
      );
      return ProviderContainer(
        overrides: [
          measurementUnitsProvider.overrideWith(
            () => MeasurementPreferences(preferences: preferences),
          ),
        ],
      );
    }

    final first = await session();
    expect(first.read(measurementUnitsProvider), MeasurementUnits.metric);
    final controller = first.read(measurementUnitsProvider.notifier);
    final saves = [
      controller.select(MeasurementUnits.imperial),
      controller.select(MeasurementUnits.metric),
      controller.select(MeasurementUnits.imperial),
    ];
    expect(first.read(measurementUnitsProvider), MeasurementUnits.imperial);
    await Future.wait(saves);
    first.dispose();
    final restored = await session();
    addTearDown(restored.dispose);
    expect(restored.read(measurementUnitsProvider), MeasurementUnits.imperial);
  });
}
