import 'package:cat_tinder/ui/theme.dart';
import 'package:cat_tinder/ui/widgets/application/pagination.dart';
import 'package:flutter/material.dart';

/// Every composition, with representative shapes, boundaries and mobile layouts.
class PaginationSheet extends StatelessWidget {
  const PaginationSheet({super.key});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.ui.colors.bgPrimary,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: 1248,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final style in PaginationStyle.values)
              _Example(
                label: style.name,
                style: style,
                page: style == PaginationStyle.pageMinimal
                    ? 1
                    : style == PaginationStyle.card
                    ? 18
                    : 5,
                enabled: style != PaginationStyle.cardGroupLeft,
              ),
            const _Example(
              label: 'Circle numbers · short range',
              shape: PaginationShape.circle,
              page: 2,
              pageCount: 4,
            ),
            const _Example(label: 'Single page', page: 1, pageCount: 1),
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Example(label: 'Mobile · page', mobile: true, page: 1),
                _Example(
                  label: 'Mobile · grouped',
                  mobile: true,
                  style: PaginationStyle.cardGroupRight,
                ),
                _Example(
                  label: 'Mobile · advanced',
                  mobile: true,
                  style: PaginationStyle.cardAdvanced,
                  page: 18,
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _Example extends StatefulWidget {
  const _Example({
    required this.label,
    this.style = PaginationStyle.page,
    this.shape = PaginationShape.square,
    this.page = 5,
    this.pageCount = 18,
    this.mobile = false,
    this.enabled = true,
  });
  final String label;
  final PaginationStyle style;
  final PaginationShape shape;
  final int page, pageCount;
  final bool mobile, enabled;
  @override
  State<_Example> createState() => _ExampleState();
}

class _ExampleState extends State<_Example> {
  late int page = widget.page;
  int pageSize = 10;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.mobile ? 407 : 1248,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Text(
            '${widget.label}${widget.enabled ? '' : ' · disabled'}',
            style: context.ui.text.textXs.copyWith(
              color: context.ui.colors.textTertiary,
            ),
          ),
          Pagination(
            page: page,
            pageCount: widget.pageCount,
            style: widget.style,
            shape: widget.shape,
            mobile: widget.mobile,
            pageSize: pageSize,
            onPageChanged: widget.enabled
                ? (next) => setState(() => page = next)
                : null,
            onPageSizeChanged: widget.enabled
                ? (next) => setState(() => pageSize = next)
                : null,
          ),
        ],
      ),
    ),
  );
}
