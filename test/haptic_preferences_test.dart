import 'package:cat_tinder/state/haptics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('haptic preference applies immediately and the final choice survives restart', () async {
    final original = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = original);
    Future<ProviderContainer> session() async {
      final preferences = await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(
          allowList: {HapticPreferences.storageKey},
        ),
      );
      return ProviderContainer(
        overrides: [
          hapticsProvider.overrideWith(
            () => HapticPreferences(preferences: preferences),
          ),
        ],
      );
    }

    final first = await session();
    expect(first.read(hapticsProvider), true);
    final controller = first.read(hapticsProvider.notifier);
    final saves = [
      controller.select(false),
      controller.select(true),
      controller.select(false),
    ];
    expect(first.read(hapticsProvider), false);
    await Future.wait(saves);
    first.dispose();
    final restored = await session();
    addTearDown(restored.dispose);
    expect(restored.read(hapticsProvider), false);
  });
}
