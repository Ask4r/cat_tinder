import 'package:cat_tinder/ui/widgets/application/pagination.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../internal/catalog_theme.dart';
import '../../../../internal/focus_preview.dart';

enum _Callback { update, noop, disabled }

Widget buildPaginationPlayground(BuildContext context) {
  final knobs = context.knobs;
  final dark = knobs.boolean(label: 'Dark theme');
  final style = knobs.object.dropdown(
    label: 'style',
    options: PaginationStyle.values,
    initialOption: PaginationStyle.page,
    labelBuilder: (v) => v.name,
  );
  final shape = knobs.object.dropdown(
    label: 'shape',
    options: PaginationShape.values,
    initialOption: PaginationShape.square,
    labelBuilder: (v) => v.name,
  );
  final mobile = knobs.boolean(label: 'mobile');
  final page = knobs.int.input(
    label: 'page',
    initialValue: 1,
    description:
        'Starting page. Changing this knob resets the interactive selection.',
  );
  final pageCount = knobs.int.input(label: 'pageCount', initialValue: 18);
  final pageSize = knobs.int.input(label: 'pageSize', initialValue: 10);
  final sizesText = knobs.string(
    label: 'pageSizes',
    initialValue: '10, 20, 50, 100',
    description:
        'Comma-separated positive integers; empty supplies an empty list.',
  );
  _Callback callback(String label, _Callback initial) => knobs.object.dropdown(
    label: label,
    options: _Callback.values,
    initialOption: initial,
    labelBuilder: (v) => v.name,
    description: 'update changes local preview state; noop stays enabled; disabled supplies null.',
  );
  final pageCallback = callback('onPageChanged', _Callback.update);
  final sizeCallback = callback('onPageSizeChanged', _Callback.disabled);
  final width = knobs.double.slider(
    label: 'Preview width',
    initialValue: 1216,
    min: 280,
    max: 1440,
  );
  final reducedMotion = knobs.boolean(label: 'Reduced motion');
  final sizes = sizesText.trim().isEmpty
      ? <int?>[]
      : sizesText.split(',').map((v) => int.tryParse(v.trim())).toList();
  final valid =
      pageCount > 0 &&
      page >= 1 &&
      page <= pageCount &&
      pageSize > 0 &&
      sizes.every((v) => v != null && v > 0);
  return buildCatalogTheme(
    dark: dark,
    child: MediaQuery(
      data: MediaQuery.of(context).copyWith(
        disableAnimations:
            reducedMotion || MediaQuery.disableAnimationsOf(context),
      ),
      child: Center(
        child: SingleChildScrollView(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(24),
            child: valid
                ? _PaginationPreview(
                    initialPage: page,
                    pageCount: pageCount,
                    initialPageSize: pageSize,
                    pageSizes: sizes.cast<int>(),
                    style: style,
                    shape: shape,
                    mobile: mobile,
                    pageCallback: pageCallback,
                    sizeCallback: sizeCallback,
                    width: width,
                  )
                : const SizedBox(
                    width: 480,
                    child: Text(
                      'Use a positive pageCount and pageSize, a page between 1 and pageCount, and positive integer pageSizes.',
                    ),
                  ),
          ),
        ),
      ),
    ),
  );
}

class _PaginationPreview extends StatefulWidget {
  const _PaginationPreview({
    required this.initialPage,
    required this.pageCount,
    required this.initialPageSize,
    required this.pageSizes,
    required this.style,
    required this.shape,
    required this.mobile,
    required this.pageCallback,
    required this.sizeCallback,
    required this.width,
  });
  final int initialPage, pageCount, initialPageSize;
  final List<int> pageSizes;
  final PaginationStyle style;
  final PaginationShape shape;
  final bool mobile;
  final _Callback pageCallback, sizeCallback;
  final double width;
  @override
  State<_PaginationPreview> createState() => _PaginationPreviewState();
}

class _PaginationPreviewState extends State<_PaginationPreview> {
  late int page = widget.initialPage;
  late int pageSize = widget.initialPageSize;
  @override
  void didUpdateWidget(_PaginationPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialPage != oldWidget.initialPage ||
        page > widget.pageCount) {
      page = widget.initialPage;
    }
    if (widget.initialPageSize != oldWidget.initialPageSize) {
      pageSize = widget.initialPageSize;
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.width,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        Text('Page $page of ${widget.pageCount} · $pageSize per page'),
        const Text(
          'Page count is supplied independently; changing page size updates only pageSize in this preview.',
        ),
        FocusPreview(
          canFocus:
              widget.pageCallback != _Callback.disabled ||
              (!widget.mobile &&
                  widget.sizeCallback != _Callback.disabled &&
                  const [
                    PaginationStyle.cardMinimalLeft,
                    PaginationStyle.cardMinimalRight,
                    PaginationStyle.cardMinimalCenter,
                    PaginationStyle.cardAdvanced,
                    PaginationStyle.cardAdvancedCenter,
                  ].contains(widget.style)),
          child: Pagination(
            page: page,
            pageCount: widget.pageCount,
            pageSize: pageSize,
            pageSizes: widget.pageSizes,
            style: widget.style,
            shape: widget.shape,
            mobile: widget.mobile,
            onPageChanged: widget.pageCallback == _Callback.disabled
                ? null
                : (next) {
                    if (widget.pageCallback == _Callback.update) {
                      setState(() => page = next);
                    }
                  },
            onPageSizeChanged: widget.sizeCallback == _Callback.disabled
                ? null
                : (next) {
                    if (widget.sizeCallback == _Callback.update) {
                      setState(() => pageSize = next);
                    }
                  },
          ),
        ),
      ],
    ),
  );
}
