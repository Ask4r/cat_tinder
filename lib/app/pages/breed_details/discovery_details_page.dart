import 'package:cached_query/cached_query.dart';
import 'package:flutter/material.dart';
import 'package:cat_tinder/ui/widgets/internal/selection_foreground.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cat_tinder/state/breeds.dart';
import 'package:cat_tinder/state/measurement_units.dart';

import 'package:cat_tinder/api/breeds/breed.dart';
import 'package:cat_tinder/api/images/photograph_query.dart';
import 'package:cat_tinder/state/discovery.dart';
import 'package:cat_tinder/ui/theme.dart';
import 'package:cat_tinder/ui/widgets/base/app_button.dart';
import 'package:cat_tinder/ui/widgets/application/loading_state.dart';

import '../../layouts/application_layout.dart';
import '../../layouts/application_page.dart';
import 'breed_information.dart';
import 'detail_photograph.dart';
import 'detail_recovery.dart';

class DiscoveryDetailsPage extends ConsumerStatefulWidget {
  const DiscoveryDetailsPage({
    super.key,
    required this.encounter,
    required this.onBack,
  });
  final Encounter encounter;
  final VoidCallback onBack;

  @override
  ConsumerState<DiscoveryDetailsPage> createState() =>
      _DiscoveryDetailsPageState();
}

class _DiscoveryDetailsPageState extends ConsumerState<DiscoveryDetailsPage> {
  late final _queries = ref.read(breedQueriesProvider);
  late final _query = _queries.details(widget.encounter.image.breeds.first.id);

  @override
  Widget build(BuildContext context) {
    final seed = widget.encounter.image.breeds.first;
    final units = ref.watch(measurementUnitsProvider);
    final ui = context.ui;
    return ApplicationPage(
      scrollKey: 'discovery-details-${widget.encounter.number}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ui.space(6),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              hierarchy: AppButtonHierarchy.secondary,
              size: AppButtonSize.sm,
              label: 'Back',
              icon: 'arrow-left',
              onPressed: widget.onBack,
            ),
          ),
          SelectionArea(
            child: SelectionForeground(
              child: Text(
                seed.name,
                style: ui.text.textXl.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final desktop =
                  MediaQuery.sizeOf(context).width >=
                  ApplicationLayout.desktopBreakpoint;
              final photograph = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ui.space(3),
                children: [
                  SizedBox(
                    height: desktop ? 420 : 300,
                    child: DetailPhotograph(
                      url: widget.encounter.image.url,
                      bytes: widget.encounter.bytes,
                      breedName: seed.name,
                      query: photographQuery(
                        _queries.api,
                        _queries.cache,
                        widget.encounter.image.url,
                      ),
                    ),
                  ),
                  SelectionArea(
                    child: SelectionForeground(
                      child: Text(
                        seed.name,
                        style: ui.text.textSm.copyWith(
                          color: ui.colors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              );
              final information = StreamBuilder<QueryStatus<Breed>>(
                stream: _query.stream,
                initialData: _query.state,
                builder: (context, snapshot) {
                  final result = snapshot.data!;
                  final loading =
                      result.data == null &&
                      (result.isInitial || result.isLoading);
                  return AnimatedSwitcher(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    switchInCurve: Curves.easeInOut,
                    switchOutCurve: Curves.easeInOut,
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        for (final child in [...previous, ?current])
                          IgnorePointer(
                            key: child.key,
                            ignoring: child != current,
                            child: ExcludeFocus(
                              excluding: child != current,
                              child: ExcludeSemantics(
                                excluding: child != current,
                                child: child,
                              ),
                            ),
                          ),
                      ],
                    ),
                    child: loading
                        ? _InformationStatus(
                            key: const ValueKey('loading'),
                            desktop: desktop,
                            child: const LoadingState(
                              text: 'Loading breed details...',
                            ),
                          )
                        : Column(
                            key: const ValueKey('information'),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: ui.space(6),
                            children: [
                              if (result.isError)
                                _InformationStatus(
                                  desktop: desktop,
                                  child: DetailRecovery(
                                    title: "Couldn't load breed details",
                                    message:
                                        'Check your connection and try again.',
                                    onRetry: _query.refetch,
                                  ),
                                )
                              else if (result.isLoading || result.isInitial)
                                const LoadingState(
                                  text: 'Loading breed details...',
                                ),
                              BreedInformation(
                                units: units,
                                breed: result.data?.withFallback(seed) ?? seed,
                              ),
                            ],
                          ),
                  );
                },
              );
              if (!desktop) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: ui.space(6),
                  children: [photograph, information],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: ui.space(12),
                children: [
                  SizedBox(
                    width: (constraints.maxWidth - ui.space(12)) * 448 / 1168,
                    child: photograph,
                  ),
                  Expanded(child: information),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Matches the reference status region, growing for enlarged text when needed.
class _InformationStatus extends StatelessWidget {
  const _InformationStatus({
    super.key,
    required this.desktop,
    required this.child,
  });
  final bool desktop;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: desktop ? 420 : 222),
    alignment: Alignment.center,
    child: child,
  );
}
