import 'package:cached_query/cached_query.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cat_tinder/api/breeds/breed.dart';
import 'package:cat_tinder/api/breeds/breed_page.dart';
import 'package:cat_tinder/state/breeds.dart';
import 'package:cat_tinder/ui/theme.dart';
import 'package:cat_tinder/ui/widgets/application/page_header.dart';
import 'package:cat_tinder/ui/widgets/application/pagination.dart';
import 'package:cat_tinder/ui/widgets/application/loading_state.dart';
import 'package:cat_tinder/ui/widgets/application/empty_state.dart';
import 'package:cat_tinder/ui/widgets/base/app_button.dart';
import 'package:cat_tinder/ui/widgets/internal/selection_area.dart';
import 'package:cat_tinder/ui/widgets/internal/selection_foreground.dart';

import '../../layouts/application_layout.dart';
import 'breed_card.dart';
import 'photograph_retention.dart';

class BreedsPage extends ConsumerStatefulWidget {
  const BreedsPage({super.key, required this.onDetails});
  final ValueChanged<Breed> onDetails;
  @override
  ConsumerState<BreedsPage> createState() => _BreedsPageState();
}

class _BreedsPageState extends ConsumerState<BreedsPage> {
  final _photographs = PhotographRetention();
  late var _query = ref
      .read(breedQueriesProvider)
      .catalog(page: 0, limit: _pageSize);
  static const _pageSize = 6;
  int _page = 1;

  @override
  void dispose() {
    _photographs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final desktop =
        MediaQuery.sizeOf(context).width >= ApplicationLayout.desktopBreakpoint;
    return StreamBuilder<QueryStatus<BreedPage>>(
      stream: _query.stream,
      builder: (context, snapshot) {
        // StreamBuilder retains the old snapshot when its stream changes.
        // Read the selected query so another page's data is never displayed.
        final result = _query.state;
        final catalog = result.data;
        final breeds = catalog?.breeds;
        final pageCount = ((catalog?.total ?? 1) / _pageSize).ceil();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ui.space(6),
          children: [
            const PageHeader(
              title: 'Explore breeds',
              supportingText:
                  'Find a familiar favourite or discover a new breed.',
            ),
            Row(
              spacing: ui.space(2),
              children: [
                AppSelectionArea(
                  child: Semantics(
                    header: true,
                    child: SelectionForeground(
                      child: Text(
                        'All breeds',
                        style: ui.text.textLg.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                if (breeds != null) BreedTag('${catalog!.total}'),
              ],
            ),
            AnimatedSwitcher(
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
              child: breeds == null
                  ? Container(
                      key: ValueKey(result.isError ? 'error' : 'loading'),
                      constraints: BoxConstraints(
                        minHeight: ApplicationLayout.statusMinHeight(
                          context,
                          desktop ? 402 : 378,
                        ),
                      ),
                      alignment: Alignment.center,
                      padding: EdgeInsets.all(ui.space(desktop ? 6 : 3)),
                      child: result.isError
                          ? EmptyState(
                              size: desktop
                                  ? EmptyStateSize.md
                                  : EmptyStateSize.sm,
                              icon: 'alert-circle',
                              title: "Couldn't load breeds",
                              message: "We couldn't load the breeds. Check your connection and try again.",
                              actions: [
                                Semantics(
                                  identifier: 'retry_button',
                                  child: AppButton(
                                    label: 'Try again',
                                    size: desktop
                                        ? AppButtonSize.md
                                        : AppButtonSize.sm,
                                    onPressed: _query.refetch,
                                  ),
                                ),
                              ],
                            )
                          : LoadingState(
                              size: desktop
                                  ? LoadingStateSize.md
                                  : LoadingStateSize.sm,
                            ),
                    )
                  : Column(
                      key: const ValueKey('catalog'),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: ui.space(6),
                      children: [
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final columns =
                                !desktop ||
                                    MediaQuery.textScalerOf(context).scale(16) >
                                        24
                                ? 1
                                : constraints.maxWidth < 1000
                                ? 2
                                : 3;
                            final width =
                                (constraints.maxWidth -
                                    ui.space(8) * (columns - 1)) /
                                columns;
                            return Wrap(
                              spacing: ui.space(8),
                              runSpacing: ui.space(6),
                              children: [
                                for (final breed in breeds)
                                  SizedBox(
                                    key: ValueKey(breed.id),
                                    width: width,
                                    child: BreedCard(
                                      breed: breed,
                                      onPhotographReady: (image) => _photographs
                                          .retain(context, breed.id, image),
                                      onOpen: () => widget.onDetails(breed),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                        Pagination(
                          page: _page,
                          pageCount: pageCount,
                          mobile:
                              !desktop ||
                              MediaQuery.textScalerOf(context).scale(16) > 24,
                          onPageChanged: (next) {
                            setState(() {
                              _page = next;
                              _query = ref
                                  .read(breedQueriesProvider)
                                  .catalog(page: next - 1, limit: _pageSize);
                            });
                            Scrollable.maybeOf(context)?.position.jumpTo(0);
                          },
                        ),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}
