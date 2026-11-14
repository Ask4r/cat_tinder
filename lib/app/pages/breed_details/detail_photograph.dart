import 'dart:async';

import 'package:cached_query/cached_query.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:cat_tinder/ui/theme.dart';
import 'package:cat_tinder/ui/widgets/application/loading_state.dart';

import '../../widgets/web_photograph.dart';
import 'detail_recovery.dart';

/// Retries the captured photograph without involving discovery readiness/state.
class DetailPhotograph extends StatefulWidget {
  const DetailPhotograph({
    super.key,
    required this.url,
    required this.breedName,
    required this.query,
    this.bytes,
  });
  final String url;
  final String breedName;
  final Uint8List? bytes;
  final Query<Uint8List> query;
  @override
  State<DetailPhotograph> createState() => _DetailPhotographState();
}

class _DetailPhotographState extends State<DetailPhotograph> {
  ImageProvider? _image;
  Timer? _deadline;
  bool _failed = false;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool retry = false}) async {
    _deadline?.cancel();
    if (retry) {
      await _image?.evict();
      if (!mounted) return;
    }
    setState(() {
      _failed = false;
      _ready = false;
      _image = null;
    });
    _deadline = Timer(const Duration(seconds: 12), _fail);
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
    _deadline?.cancel();
    setState(() => _failed = true);
  }

  void _decoded() {
    if (!mounted || _failed || _ready) return;
    _deadline?.cancel();
    _ready = true;
  }

  @override
  void dispose() {
    _deadline?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(context.ui.radii.xl),
    child: ColoredBox(
      color: context.ui.colors.bgSecondary,
      child: _failed
          ? Center(
              child: SingleChildScrollView(
                child: DetailRecovery(
                  title: "Couldn't load this photo",
                  message: "This breed photo couldn't load.",
                  onRetry: () => _load(retry: true),
                ),
              ),
            )
          : _image == null
          ? const Center(child: LoadingState(text: 'Loading photo...'))
          : Image(
              image: _image!,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              semanticLabel: 'Photograph of a ${widget.breedName} cat',
              frameBuilder: (context, child, frame, synchronous) {
                if (synchronous || frame != null) {
                  if (!_ready) {
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => _decoded(),
                    );
                  }
                  return child;
                }
                return const Center(
                  child: LoadingState(text: 'Loading photo...'),
                );
              },
              errorBuilder: (context, error, stack) {
                WidgetsBinding.instance.addPostFrameCallback((_) => _fail());
                return const Center(
                  child: LoadingState(text: 'Loading photo...'),
                );
              },
            ),
    ),
  );
}
