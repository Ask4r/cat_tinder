import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cat_tinder/state/haptics.dart';
import 'package:cat_tinder/ui/widgets/internal/selection_area.dart';
import 'package:cat_tinder/ui/widgets/internal/selection_foreground.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cat_tinder/state/discovery.dart';
import 'package:cat_tinder/ui/theme.dart';
import 'package:cat_tinder/ui/widgets/application/page_header.dart';

import 'card_foreground_column.dart';
import 'discovery_stage.dart';
import 'discovery_web_prefetcher.dart';

class DiscoverPage extends ConsumerStatefulWidget {
  const DiscoverPage({super.key, required this.onDetails});
  final ValueChanged<Encounter> onDetails;

  @override
  ConsumerState<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends ConsumerState<DiscoverPage> {
  final _prefetcher = DiscoveryWebPrefetcher();

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(discoveryProvider.select((state) => state.sessionLikes), (
      previous,
      likes,
    ) {
      if (previous != null && likes > previous && ref.read(hapticsProvider)) {
        // Device feedback is best-effort and never blocks an accepted vote.
        HapticFeedback.lightImpact().ignore();
      }
    });
    final discovery = ref.watch(discoveryProvider);
    final actions = ref.read(discoveryProvider.notifier);
    _prefetcher.update(context, discovery);
    return CardForegroundColumn(
      cardIndex: 2,
      children: [
        const PageHeader(
          title: 'Discover cats',
          supportingText: 'One cat at a time. Find your favourites.',
        ),
        SizedBox(height: context.ui.space(6)),
        DiscoveryStage(
          discovery: discovery,
          actions: actions,
          onDetails: widget.onDetails,
        ),
        SizedBox(height: context.ui.space(6)),
        AppSelectionArea(
          child: SelectionForeground(
            child: Text(
              'Swipe left to dislike · Swipe right to like',
              textAlign: TextAlign.center,
              style: context.ui.text.textSm.copyWith(
                color: context.ui.colors.textTertiary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
