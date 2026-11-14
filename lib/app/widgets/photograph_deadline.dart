import 'dart:async';

import 'package:flutter/widgets.dart';

/// Allows a resumed frame to confirm image readiness before reporting timeout.
class PhotographDeadline {
  PhotographDeadline(this.duration, this.onTimeout);

  final Duration duration;
  final VoidCallback onTimeout;
  Timer? _timer;

  void start() {
    if (_timer != null) return;
    late final Timer timer;
    timer = Timer(duration, () async {
      // Flutter suspends frames while hidden. A completed image can report its
      // readiness in the first resumed frame's post-frame callbacks.
      await WidgetsBinding.instance.endOfFrame;
      if (_timer != timer) return;
      _timer = null;
      onTimeout();
    });
    _timer = timer;
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }
}
