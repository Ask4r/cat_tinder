import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final hapticsProvider = NotifierProvider<HapticPreferences, bool>(
  HapticPreferences.new,
);

class HapticPreferences extends Notifier<bool> {
  HapticPreferences({this.preferences});

  static const storageKey = 'hapticFeedback';
  final SharedPreferencesWithCache? preferences;
  Future<void> _pendingSave = Future.value();

  @override
  bool build() => preferences?.getBool(storageKey) ?? true;

  Future<void> select(bool enabled) {
    state = enabled;
    _pendingSave = _pendingSave.then((_) async {
      try {
        await preferences?.setBool(storageKey, enabled);
      } catch (error, stack) {
        log(
          'Could not save haptic preference',
          error: error,
          stackTrace: stack,
        );
      }
    });
    return _pendingSave;
  }
}
