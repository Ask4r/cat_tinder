import 'package:cached_query/cached_query.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cat_tinder/ui/theme.dart';
import 'package:cat_tinder/ui/widgets/application/loading_state.dart';

import 'remote_photograph.dart';
import 'detail_recovery.dart';
import '../layouts/application_layout.dart';

class DetailPhotograph extends StatelessWidget {
  const DetailPhotograph({
    super.key,
    required this.url,
    required this.breedName,
    required this.query,
    this.bytes,
  });
  final String url;
  final String breedName;
  final Query<Uint8List> query;
  final Uint8List? bytes;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(context.ui.radii.xl),
    child: ColoredBox(
      color: context.ui.colors.bgSecondary,
      child: RemotePhotograph(
        height:
            MediaQuery.sizeOf(context).width >=
                ApplicationLayout.desktopBreakpoint
            ? 420
            : 300,
        key: ValueKey(url),
        url: url,
        bytes: bytes,
        query: query,
        semanticLabel: 'Photograph of a $breedName cat',
        loading: const Center(child: LoadingState(text: 'Loading photo...')),
        errorBuilder: (retry) => Center(
          child: DetailRecovery(
            title: "Couldn't load this photo",
            message: "This breed photo couldn't load.",
            onRetry: retry,
          ),
        ),
      ),
    ),
  );
}
