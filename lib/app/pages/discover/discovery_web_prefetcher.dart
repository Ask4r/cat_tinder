import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:cat_tinder/state/discovery.dart';

import '../../widgets/web_photograph.dart';

/// Warms Flutter's browser image cache for the front of the discovery queue.
class DiscoveryWebPrefetcher {
  final _prefetched = <String>{};
  final _failed = <String>{};
  int _recovery = 0;
  DiscoveryState? _latest;

  void update(BuildContext context, DiscoveryState discovery) {
    if (!kIsWeb) return;
    _latest = discovery;
    if (discovery.current?.photoReady == true) {
      _failed.remove(discovery.current!.image.url);
    }
    if (_recovery != discovery.photographRecovery) {
      _recovery = discovery.photographRecovery;
      _prefetched.clear();
    }
    final queuedUrls = discovery.queue.map((entry) => entry.image.url).toSet();
    for (final url in _failed.difference(queuedUrls)) {
      unawaited(webPhotograph(url).evict());
    }
    _failed.retainAll(queuedUrls);
    final urls = discovery.queue
        .take(3)
        .map((entry) => entry.image.url)
        .toSet();
    _prefetched.retainAll(urls);
    for (final url in urls) {
      if (!_prefetched.add(url)) continue;
      final recovery = _recovery;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!context.mounted) return;
        if (_failed.remove(url)) await webPhotograph(url).evict();
        if (!context.mounted) return;
        unawaited(
          precacheImage(
            webPhotograph(url),
            context,
            onError: (_, _) {
              _failed.add(url);
              if (recovery != _recovery && context.mounted) {
                _prefetched.remove(url);
                update(context, _latest!);
                WidgetsBinding.instance.ensureVisualUpdate();
              }
            },
          ),
        );
      });
    }
  }
}
