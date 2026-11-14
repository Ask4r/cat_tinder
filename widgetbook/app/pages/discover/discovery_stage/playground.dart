import 'dart:async';

import 'package:cat_tinder/api/images/cat_image.dart';
import 'package:cat_tinder/app/pages/discover/discovery_stage.dart';
import 'package:cat_tinder/state/discovery.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../internal/catalog_breed.dart';
import '../../../../internal/catalog_theme.dart';
import '../../../../internal/focus_preview.dart';

enum _Example { ready, failedPhoto, loading, exhausted }

Widget buildDiscoveryStagePlayground(BuildContext context) {
  final knobs = context.knobs;
  final example = knobs.object.dropdown(
    label: 'Initial state',
    options: _Example.values,
    initialOption: _Example.ready,
    labelBuilder: (v) => v.name,
  );
  final name = knobs.string(label: 'Breed name', initialValue: 'Abyssinian');
  final width = knobs.double.slider(
    label: 'Preview width',
    initialValue: 480,
    min: 280,
    max: 720,
  );
  final dark = knobs.boolean(label: 'Dark theme');
  final reduced = knobs.boolean(label: 'Reduced motion');
  return buildCatalogTheme(
    dark: dark,
    child: MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
      child: ProviderScope(
        key: ValueKey((example, name)),
        overrides: [
          discoveryProvider.overrideWith(
            () => _CatalogDiscovery(example, name),
          ),
        ],
        child: _Preview(width: width),
      ),
    ),
  );
}

class _Preview extends ConsumerWidget {
  const _Preview({required this.width});
  final double width;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(discoveryProvider);
    final actions = ref.read(discoveryProvider.notifier) as _CatalogDiscovery;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 24,
            children: [
              Text('Offline sample image · ${actions.lastAction}'),
              FocusPreview(
                child: DiscoveryStage(
                  discovery: state,
                  actions: actions,
                  onDetails: (_) => actions.report('View breed details'),
                ),
              ),
              Wrap(
                spacing: 12,
                children: [
                  TextButton(
                    onPressed: actions.reset,
                    child: const Text('Reset example'),
                  ),
                  TextButton(
                    onPressed: actions.failPhoto,
                    child: const Text('Fail current photo'),
                  ),
                  TextButton(
                    onPressed: actions.refill,
                    child: const Text('Supply next cards'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Catalog-owned data and callback simulation. The stage/card, gestures, focus,
// image decoding, tilt, exit and entrance animations are production widgets.
class _CatalogDiscovery extends Discovery {
  _CatalogDiscovery(this.example, this.name);
  final _Example example;
  final String name;
  int _number = 0;
  String lastAction = 'Drag the card or use its controls';
  Timer? _retry;

  Encounter _encounter({bool failed = false}) => Encounter(
    _number++,
    CatImage(
      id: 'catalog',
      url: catalogPhotoUrl,
      breeds: [catalogBreed(name: name)],
    ),
    bytes: failed ? null : catalogPhotoBytes,
    photoFailed: failed,
    photoReady: !failed,
  );

  DiscoveryState _initial() => switch (example) {
    _Example.loading => DiscoveryState(refilling: true),
    _Example.exhausted => DiscoveryState(
      error: 'The next cats could not load. Try again.',
    ),
    _ => DiscoveryState(
      queue: [_encounter(failed: example == _Example.failedPhoto)],
    ),
  };
  @override
  DiscoveryState build() {
    ref.onDispose(() => _retry?.cancel());
    return _initial();
  }

  void reset() {
    _retry?.cancel();
    lastAction = 'Example reset';
    state = _initial();
  }

  void report(String message) {
    lastAction = message;
    state = DiscoveryState(
      queue: state.queue,
      error: state.error,
      refilling: state.refilling,
    );
  }

  void failPhoto() {
    _retry?.cancel();
    state = DiscoveryState(queue: [_encounter(failed: true)]);
  }

  @override
  void decide(int number, bool liked) {
    if (state.current?.number != number || state.current!.photoFailed) return;
    lastAction = liked
        ? 'Liked (local callback only)'
        : 'Disliked (local callback only)';
    state = DiscoveryState(queue: [_encounter()]);
  }

  @override
  void skip(int number) {
    if (state.current?.number != number) return;
    lastAction = 'Skipped without voting';
    state = DiscoveryState(queue: [_encounter()]);
  }

  @override
  void retryPhotograph(int number) {
    if (state.current?.number != number) return;
    final current = state.current!;
    lastAction = 'Retried the same photo';
    state = DiscoveryState(
      queue: [Encounter(number, current.image, bytes: catalogPhotoBytes)],
    );
  }

  @override
  void photographLoaded(int number) {}
  @override
  void photographFailed(int number) {
    if (state.current?.number != number) return;
    state = DiscoveryState(
      queue: [Encounter(number, state.current!.image, photoFailed: true)],
    );
  }

  @override
  Future<void> refill() async {
    _retry?.cancel();
    state = DiscoveryState(refilling: true);
    _retry = Timer(const Duration(milliseconds: 700), () {
      lastAction = 'Supplied next cards (simulated delay)';
      state = DiscoveryState(queue: [_encounter()]);
    });
  }
}
