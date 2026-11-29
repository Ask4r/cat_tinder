import 'package:flutter/widgets.dart';

/// Keeps visited catalog photographs live in Flutter's image cache until the
/// owning catalog is disposed. Flutter still owns decoding and cache lookup.
class PhotographRetention {
  final _streams = <ImageProvider, ImageStream>{};
  final _listener = ImageStreamListener(
    (image, _) => image.dispose(),
    onError: (_, _) {},
  );

  void retain(BuildContext context, ImageProvider image) {
    final stream = image.resolve(createLocalImageConfiguration(context));
    final previous = _streams[image];
    if (previous?.key == stream.key) return;
    previous?.removeListener(_listener);
    _streams[image] = stream;
    stream.addListener(_listener);
  }

  void dispose() {
    for (final stream in _streams.values) {
      stream.removeListener(_listener);
    }
    _streams.clear();
  }
}
