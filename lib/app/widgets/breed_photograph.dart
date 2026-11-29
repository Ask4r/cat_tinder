import 'package:cached_query/cached_query.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cat_tinder/api/breeds/breed.dart';
import 'package:cat_tinder/api/images/photograph_query.dart';
import 'package:cat_tinder/state/breeds.dart';
import 'package:cat_tinder/ui/theme.dart';
import 'package:cat_tinder/ui/widgets/application/empty_state.dart';
import 'package:cat_tinder/ui/widgets/application/loading_state.dart';
import 'package:cat_tinder/ui/widgets/base/app_button.dart';

import 'detail_recovery.dart';
import 'remote_photograph.dart';
import '../layouts/application_layout.dart';

/// Representative breed imagery shared by catalog cards and their details.
class BreedPhotograph extends ConsumerStatefulWidget {
  const BreedPhotograph({
    super.key,
    required this.breed,
    this.card = false,
    this.onReady,
  });
  final Breed breed;
  final bool card;
  final ValueChanged<ImageProvider>? onReady;
  @override
  ConsumerState<BreedPhotograph> createState() => _BreedPhotographState();
}

class _BreedPhotographState extends ConsumerState<BreedPhotograph> {
  late final _queries = ref.read(breedQueriesProvider);

  Widget _failure(VoidCallback retry) => Center(
    child: widget.card
        ? Padding(
            padding: EdgeInsets.all(context.ui.space(3)),
            child: EmptyState(
              size: EmptyStateSize.sm,
              icon: 'alert-circle',
              title: "Couldn't load photo",
              message: 'Try again to see this breed.',
              actions: [
                AppButton(
                  label: 'Try again',
                  size: AppButtonSize.sm,
                  onPressed: retry,
                ),
              ],
            ),
          )
        : DetailRecovery(
            title: "Couldn't load this photo",
            message: "This breed photo couldn't load.",
            onRetry: retry,
          ),
  );

  @override
  Widget build(BuildContext context) {
    final query = _queries.photograph(widget.breed);
    final desktop =
        MediaQuery.sizeOf(context).width >= ApplicationLayout.desktopBreakpoint;
    final height = widget.card
        ? (desktop ? 216.0 : 200.0)
        : (desktop ? 420.0 : 300.0);
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          widget.card ? 0 : context.ui.radii.xl,
        ),
        child: ColoredBox(
          color: context.ui.colors.bgSecondary,
          child: StreamBuilder<QueryStatus<String?>>(
            // Metadata changes select a new query and discard the old snapshot.
            key: ValueKey(query.key),
            stream: query.stream,
            initialData: query.state,
            builder: (context, snapshot) {
              final result = snapshot.data!;
              final loading = Center(
                child: LoadingState(
                  text: widget.card ? 'Loading...' : 'Loading photo...',
                ),
              );
              if (result.data case final url?) {
                final query = photographQuery(
                  _queries.api,
                  _queries.cache,
                  url,
                );
                return RemotePhotograph(
                  key: ValueKey(url),
                  url: url,
                  query: query,
                  semanticLabel: 'Photograph of a ${widget.breed.name} cat',
                  height: height,
                  loading: loading,
                  errorBuilder: _failure,
                  onReady: widget.onReady,
                );
              }
              if (result.isError) return _failure(query.refetch);
              if (!result.isSuccess) {
                return SizedBox(height: height, child: loading);
              }
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(context.ui.space(3)),
                  child: const EmptyState(
                    size: EmptyStateSize.sm,
                    icon: 'search',
                    title: 'No photo available',
                    message: 'You can still explore this breed’s details.',
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
