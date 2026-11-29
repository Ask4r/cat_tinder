import 'package:flutter/widgets.dart';

/// Keeps one successful photograph per visited breed live until the catalog is
/// disposed. Flutter still owns decoding and cache lookup.
class PhotographRetention {
  final _streams = <String, ImageStream>{};
  final _listener = ImageStreamListener(
    (image, _) => image.dispose(),
    onError: (_, _) {},
  );

  void retain(BuildContext context, String breedId, ImageProvider image) {
    final stream = image.resolve(createLocalImageConfiguration(context));
    final previous = _streams[breedId];
    if (previous?.key == stream.key) return;
    previous?.removeListener(_listener);
    _streams[breedId] = stream;
    stream.addListener(_listener);
  }

  void dispose() {
    for (final stream in _streams.values) {
      stream.removeListener(_listener);
    }
    _streams.clear();
  }
}
