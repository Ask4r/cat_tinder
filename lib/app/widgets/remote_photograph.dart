import 'package:cached_query/cached_query.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'web_photograph.dart';
import 'photograph_deadline.dart';

/// Retries the captured photograph without involving discovery readiness/state.
class RemotePhotograph extends StatefulWidget {
  const RemotePhotograph({
    super.key,
    required this.url,
    required this.semanticLabel,
    required this.loading,
    required this.height,
    required this.errorBuilder,
    required this.query,
    this.bytes,
    this.onReady,
  });
  final String url;
  final String semanticLabel;
  final Widget loading;
  final double height;
  final Widget Function(VoidCallback retry) errorBuilder;
  final Uint8List? bytes;
  final Query<Uint8List> query;
  final ValueChanged<ImageProvider>? onReady;
  @override
  State<RemotePhotograph> createState() => _RemotePhotographState();
}

class _RemotePhotographState extends State<RemotePhotograph> {
  ImageProvider? _image;
  late final _deadline = PhotographDeadline(const Duration(seconds: 12), _fail);
  bool _failed = false;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool retry = false}) async {
    _deadline.cancel();
    if (retry) {
      await _image?.evict();
      if (!mounted) return;
    }
    setState(() {
      _failed = false;
      _ready = false;
      _image = null;
    });
    _deadline.start();
    ImageProvider image;
    if (kIsWeb) {
      image = webPhotograph(widget.url);
    } else if (!retry && widget.bytes != null) {
      image = MemoryImage(widget.bytes!);
    } else {
      final result = await (retry
          ? widget.query.refetch()
          : widget.query.fetch());
      if (!mounted || _failed) return;
      if (!result.isSuccess || result.data == null) {
        _fail();
        return;
      }
      image = MemoryImage(result.data!);
    }
    if (mounted && !_failed) setState(() => _image = image);
  }

  void _fail() {
    if (!mounted || _failed || _ready) return;
    _deadline.cancel();
    setState(() => _failed = true);
  }

  void _decoded() {
    if (!mounted || _failed || _ready) return;
    _deadline.cancel();
    _ready = true;
    widget.onReady?.call(_image!);
  }

  @override
  void dispose() {
    _deadline.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: widget.height),
    child: _failed
        ? widget.errorBuilder(() => _load(retry: true))
        : _image == null
        ? _loading
        : Image(
            image: _image!,
            fit: BoxFit.cover,
            width: double.infinity,
            height: widget.height,
            semanticLabel: widget.semanticLabel,
            frameBuilder: (context, child, frame, synchronous) {
              if (synchronous || frame != null) {
                if (!_ready) {
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => _decoded(),
                  );
                }
                return child;
              }
              return _loading;
            },
            errorBuilder: (context, error, stack) {
              WidgetsBinding.instance.addPostFrameCallback((_) => _fail());
              return _loading;
            },
          ),
  );

  Widget get _loading => SizedBox(height: widget.height, child: widget.loading);
}
