import 'dart:ui' show ColorSpace, PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../theme.dart';
import '../assets/app_icon.dart';
import '../base/app_button.dart';
import '../internal/delegating_ripple_factory.dart';
import '../internal/focus_ring.dart';
import '../internal/pointer_feedback.dart';

enum PaginationStyle {
  pageMinimal,
  page,
  card,
  cardMinimalLeft,
  cardMinimalRight,
  cardMinimalCenter,
  cardGroupRight,
  cardGroupLeft,
  cardAdvanced,
  cardAdvancedCenter,
}

enum PaginationShape { square, circle }

/// Controlled pagination. The caller owns records, page selection and page size.
class Pagination extends StatelessWidget {
  const Pagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onPageChanged,
    this.style = PaginationStyle.page,
    this.shape = PaginationShape.square,
    this.mobile = false,
    this.pageSize = 10,
    this.pageSizes = const [10, 20, 50, 100],
    this.onPageSizeChanged,
  }) : assert(pageCount > 0),
       assert(page > 0 && page <= pageCount),
       assert(pageSize > 0);

  final int page;
  final int pageCount;
  final ValueChanged<int>? onPageChanged;
  final PaginationStyle style;
  final PaginationShape shape;
  final bool mobile;
  final int pageSize;
  final List<int> pageSizes;
  final ValueChanged<int>? onPageSizeChanged;

  bool get _advanced =>
      style == PaginationStyle.cardAdvanced ||
      style == PaginationStyle.cardAdvancedCenter;
  bool get _grouped =>
      style == PaginationStyle.cardGroupLeft ||
      style == PaginationStyle.cardGroupRight;
  bool get _minimal =>
      style == PaginationStyle.cardMinimalLeft ||
      style == PaginationStyle.cardMinimalRight ||
      style == PaginationStyle.cardMinimalCenter;

  VoidCallback? _select(int next) =>
      onPageChanged == null || next < 1 || next > pageCount
      ? null
      : () {
          if (next != page) onPageChanged!(next);
        };

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final card =
        style != PaginationStyle.page && style != PaginationStyle.pageMinimal;
    Widget text(String value) => Text(
      value,
      style: ui.text.textSm.copyWith(
        color: ui.colors.textSecondary,
        fontWeight: FontWeight.w500,
      ),
    );
    final details = text('Page $page of $pageCount');
    Widget action(bool previous, {bool icons = false, bool extreme = false}) {
      final label = extreme
          ? (previous ? 'First page' : 'Last page')
          : (previous ? 'Previous' : 'Next');
      final icon = _advanced
          ? '${extreme ? 'chevrons' : 'chevron'}-${previous ? 'left' : 'right'}'
          : 'arrow-${previous ? 'left' : 'right'}';
      return AppButton(
        label: label,
        icon: icons || (previous && !_minimal) ? icon : null,
        trailingIcon: !previous && !icons && !_minimal ? icon : null,
        iconOnly: icons,
        hierarchy: style == PaginationStyle.pageMinimal && !icons
            ? AppButtonHierarchy.linkGray
            : AppButtonHierarchy.secondary,
        size: AppButtonSize.sm,
        onPressed: extreme && (previous ? page == 1 : page == pageCount)
            ? null
            : _select(
                extreme
                    ? (previous ? 1 : pageCount)
                    : page + (previous ? -1 : 1),
              ),
      );
    }

    Widget arrows(bool previous) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: ui.space(2),
      children: [
        if (previous) action(true, icons: true, extreme: true),
        action(previous, icons: true),
        if (!previous) action(false, icons: true, extreme: true),
      ],
    );
    Widget numbers({bool compact = false}) => _PaginationRow(
      spacing: _grouped ? 0 : ui.space(.5),
      children: [
        for (final number in _pages(page, pageCount, compact: compact))
          _PaginationButton(
            label: number == null ? '…' : '$number',
            semanticLabel: number == null ? null : 'Page $number',
            selected: number == page,
            circle: shape == PaginationShape.circle && !_grouped,
            grouped: _grouped,
            onPressed: number == null ? null : _select(number),
            ellipsis: number == null,
          ),
      ],
    );
    Widget centered(Widget left, Widget center, Widget right) => Row(
      spacing: ui.space(3),
      children: [
        Expanded(
          child: Align(alignment: Alignment.centerLeft, child: left),
        ),
        center,
        Expanded(
          child: Align(alignment: Alignment.centerRight, child: right),
        ),
      ],
    );
    Widget sizeSelect({bool suffix = false}) => _PageSizeSelect(
      value: pageSize,
      values: pageSizes,
      suffix: suffix,
      onChanged: onPageSizeChanged,
    );
    Widget pageInput({bool showing = false}) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: ui.space(2),
      children: [
        text(showing ? 'Showing page' : 'Page'),
        _PageInput(page: page, pageCount: pageCount, onChanged: onPageChanged),
        text('of $pageCount'),
      ],
    );
    Widget content;
    if (_grouped) {
      content = Align(
        alignment: mobile
            ? Alignment.center
            : style == PaginationStyle.cardGroupLeft
            ? Alignment.centerLeft
            : Alignment.centerRight,
        child: Container(
          foregroundDecoration: BoxDecoration(
            border: Border.all(color: ui.colors.borderPrimary),
            borderRadius: BorderRadius.circular(ui.radii.md),
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ui.radii.md),
            boxShadow: [ui.effects.shadowXs],
          ),
          child: _PaginationRow(
            children: [
              _PaginationButton(
                label: mobile ? '' : 'Previous',
                semanticLabel: 'Previous page',
                icon: 'arrow-left',
                grouped: true,
                edge: -1,
                onPressed: _select(page - 1),
              ),
              numbers(compact: mobile),
              _PaginationButton(
                label: mobile ? '' : 'Next',
                semanticLabel: 'Next page',
                icon: 'arrow-right',
                grouped: true,
                edge: 1,
                onPressed: _select(page + 1),
              ),
            ],
          ),
        ),
      );
    } else if (mobile) {
      content = Row(
        spacing: ui.space(3),
        children: [
          _advanced ? arrows(true) : action(true, icons: true),
          Expanded(child: Center(child: details)),
          _advanced ? arrows(false) : action(false, icons: true),
        ],
      );
    } else if (_advanced) {
      final navigation = Row(
        mainAxisSize: MainAxisSize.min,
        spacing: ui.space(4),
        children: [arrows(true), numbers(), arrows(false)],
      );
      final select = Row(
        mainAxisSize: MainAxisSize.min,
        spacing: ui.space(2),
        children: [text('Rows per page'), sizeSelect()],
      );
      content = style == PaginationStyle.cardAdvancedCenter
          ? centered(pageInput(showing: true), navigation, select)
          : Row(
              spacing: ui.space(3),
              children: [
                Expanded(
                  child: Row(
                    spacing: ui.space(4),
                    children: [
                      pageInput(),
                      SizedBox(
                        height: ui.space(4),
                        child: VerticalDivider(
                          width: 1,
                          color: ui.colors.borderSecondary,
                        ),
                      ),
                      select,
                    ],
                  ),
                ),
                navigation,
              ],
            );
    } else if (_minimal) {
      final status = Row(
        mainAxisSize: MainAxisSize.min,
        spacing: ui.space(3),
        children: [
          if (style != PaginationStyle.cardMinimalRight) details,
          sizeSelect(suffix: true),
          if (style == PaginationStyle.cardMinimalRight) details,
        ],
      );
      final actions = Row(
        mainAxisSize: MainAxisSize.min,
        spacing: ui.space(3),
        children: [action(true), action(false)],
      );
      content = style == PaginationStyle.cardMinimalCenter
          ? centered(action(true), status, action(false))
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: style == PaginationStyle.cardMinimalLeft
                  ? [status, actions]
                  : [actions, status],
            );
    } else {
      content = centered(action(true), numbers(), action(false));
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: ui.colors.borderSecondary)),
      ),
      child: Padding(
        padding: card
            ? EdgeInsets.fromLTRB(
                ui.space(mobile ? 4 : 6),
                ui.space(3),
                ui.space(mobile ? 4 : 6),
                ui.space(mobile ? 3 : 4),
              )
            : EdgeInsets.only(top: ui.space(mobile ? 4 : 5)),
        child: content,
      ),
    );
  }
}

// Retain both ends and a moving current-page window; null is a noninteractive gap.
List<int?> _pages(int page, int count, {bool compact = false}) {
  final slots = compact ? 5 : 7;
  if (count <= slots) return List.generate(count, (i) => i + 1);
  final edge = compact ? 2 : 3;
  if (page <= edge || page > count - edge) {
    return [
      ...List.generate(edge, (i) => i + 1),
      null,
      ...List.generate(edge, (i) => count - edge + 1 + i),
    ];
  }
  return [
    1,
    null,
    if (!compact) page - 1,
    page,
    if (!compact) page + 1,
    null,
    count,
  ];
}

class _PaginationButton extends StatefulWidget {
  const _PaginationButton({
    required this.label,
    this.semanticLabel,
    this.selected = false,
    this.circle = false,
    this.grouped = false,
    this.ellipsis = false,
    this.icon,
    this.edge = 0,
    this.onPressed,
  });
  final String label;
  final String? semanticLabel;
  final String? icon;
  final bool selected, circle, grouped, ellipsis;
  final int edge;
  final VoidCallback? onPressed;
  @override
  State<_PaginationButton> createState() => _PaginationButtonState();
}

class _PaginationButtonState extends State<_PaginationButton> {
  final _pointer = PointerFeedback();
  bool _mousePress = false;
  Color _rippleColor = Colors.transparent;
  late final _ripple = DelegatingRippleFactory(
    resolveFactory: () {
      _mousePress = _pointer.kind == PointerDeviceKind.mouse;
      return _mousePress ? NoSplash.splashFactory : InkRipple.splashFactory;
    },
    resolveColor: (_) => _rippleColor,
  );

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    _rippleColor = ui.colors.bgPrimaryHover;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 100);
    final radius = widget.circle ? ui.radii.full : ui.radii.md;
    final corners = widget.grouped
        ? BorderRadius.horizontal(
            left: Radius.circular(widget.edge < 0 ? radius : 0),
            right: Radius.circular(widget.edge > 0 ? radius : 0),
          )
        : BorderRadius.circular(radius);
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: ui.space(1),
      children: [
        if (widget.icon != null && widget.edge < 0)
          AppIcon(widget.icon!, size: 20, color: ui.colors.fgQuaternary),
        if (widget.label.isNotEmpty) Text(widget.label),
        if (widget.icon != null && widget.edge > 0)
          AppIcon(widget.icon!, size: 20, color: ui.colors.fgQuaternary),
      ],
    );
    return MergeSemantics(
      child: Semantics(
        selected: widget.selected,
        label: widget.semanticLabel,
        child: _pointer.wrap(
          TextButton(
            clipBehavior: Clip.none,
            onPressed: widget.onPressed,
            style: ButtonStyle(
              minimumSize: WidgetStatePropertyAll(
                Size(ui.space(9), ui.space(9)),
              ),
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(
                  horizontal: ui.space(
                    widget.grouped &&
                            widget.label.isNotEmpty &&
                            widget.icon != null
                        ? 3
                        : 2,
                  ),
                ),
              ),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.standard,
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(borderRadius: corners),
              ),
              textStyle: WidgetStatePropertyAll(
                ui.text.textSm.copyWith(
                  fontWeight: widget.grouped
                      ? FontWeight.w600
                      : FontWeight.w500,
                ),
              ),
              foregroundColor: WidgetStateProperty.resolveWith(
                (states) =>
                    !widget.ellipsis && states.contains(WidgetState.disabled)
                    ? ui.colors.textQuaternary.withValues(alpha: .5)
                    : ui.colors.textQuaternary,
              ),
              overlayColor: WidgetStateProperty.resolveWith(
                (states) => !_mousePress && states.contains(WidgetState.pressed)
                    ? _rippleColor
                    : Colors.transparent,
              ),
              backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
              splashFactory: _ripple,
              animationDuration: duration,
              backgroundBuilder: (context, states, child) {
                final active =
                    widget.selected ||
                    states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.focused);
                return TweenAnimationBuilder<Color?>(
                  duration: duration,
                  curve: Curves.linear,
                  tween: ColorTween(
                    end: active
                        ? ui.colors.bgPrimaryHover
                        : widget.grouped
                        ? ui.colors.bgPrimary
                        : ui.colors.bgPrimaryHover.withValues(alpha: 0),
                  ),
                  child: child,
                  builder: (context, color, child) => Stack(
                    fit: StackFit.passthrough,
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: Ink(
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: corners,
                          ),
                        ),
                      ),
                      child!,
                      if (widget.grouped && widget.edge != 1)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                border: Border(
                                  right: BorderSide(
                                    color: ui.colors.borderPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      Positioned.fill(
                        child: FocusRing(
                          visible: states.contains(WidgetState.focused),
                          radius: widget.grouped ? 0 : radius,
                          color: ui.colors.focusRing,
                          duration: duration,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            child: ExcludeSemantics(
              excluding: widget.semanticLabel != null,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

class _PageSizeSelect extends StatelessWidget {
  const _PageSizeSelect({
    required this.value,
    required this.values,
    required this.suffix,
    required this.onChanged,
  });
  final int value;
  final List<int> values;
  final bool suffix;
  final ValueChanged<int>? onChanged;
  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Container(
      height: ui.space(9),
      padding: EdgeInsets.symmetric(horizontal: ui.space(3)),
      decoration: BoxDecoration(
        color: ui.colors.bgPrimary,
        border: Border.all(color: ui.colors.borderPrimary),
        borderRadius: BorderRadius.circular(ui.radii.md),
        boxShadow: [ui.effects.shadowXs],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: value,
          isDense: true,
          dropdownColor: ui.colors.bgPrimary,
          borderRadius: BorderRadius.circular(ui.radii.md),
          style: ui.text.textSm.copyWith(color: ui.colors.textPrimary),
          icon: Padding(
            padding: EdgeInsets.only(left: ui.space(2)),
            child: AppIcon(
              'chevron-down',
              size: 16,
              color: ui.colors.fgPrimary,
            ),
          ),
          items: [
            for (final size in {value, ...values}.toList()..sort())
              DropdownMenuItem(
                value: size,
                child: Text('$size${suffix ? ' per page' : ''}'),
              ),
          ],
          onChanged: onChanged == null
              ? null
              : (next) {
                  if (next != null && next != value) onChanged!(next);
                },
        ),
      ),
    );
  }
}

class _PageInput extends StatelessWidget {
  const _PageInput({
    required this.page,
    required this.pageCount,
    required this.onChanged,
  });
  final int page, pageCount;
  final ValueChanged<int>? onChanged;
  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(ui.radii.md),
      borderSide: BorderSide(color: ui.colors.borderPrimary),
    );
    return SizedBox(
      width:
          ui.space(9) +
          (pageCount.toString().length - 2).clamp(0, 10) * ui.space(2),
      height: ui.space(9),
      child: TextFormField(
        key: ValueKey(page),
        initialValue: '$page',
        enabled: onChanged != null,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: ui.text.textSm.copyWith(color: ui.colors.textPrimary),
        decoration: InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: ui.space(2)),
          filled: true,
          // InputDecorator blends this with its sRGB hover overlay.
          fillColor: ui.colors.bgPrimary.withValues(
            colorSpace: ColorSpace.sRGB,
          ),
          semanticCounterText: 'Page',
          border: border,
          enabledBorder: border,
        ),
        onFieldSubmitted: (value) {
          final next = int.tryParse(value);
          if (next != null && next >= 1 && next <= pageCount && next != page) {
            onChanged?.call(next);
          }
        },
      ),
    );
  }
}

// Focused controls paint last so adjacent fills cannot cover their outside ring.
// RenderFlex still owns layout, hit testing and semantics.
class _PaginationRow extends StatefulWidget {
  const _PaginationRow({required this.children, this.spacing = 0});
  final List<Widget> children;
  final double spacing;
  @override
  State<_PaginationRow> createState() => _PaginationRowState();
}

class _PaginationRowState extends State<_PaginationRow> {
  int? _focused;
  @override
  Widget build(BuildContext context) => _FocusPaintRow(
    focused: _focused,
    spacing: widget.spacing,
    children: [
      for (var i = 0; i < widget.children.length; i++)
        Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onFocusChange: (focused) {
            if (focused) setState(() => _focused = i);
          },
          child: widget.children[i],
        ),
    ],
  );
}

class _FocusPaintRow extends Row {
  const _FocusPaintRow({
    required this.focused,
    required super.spacing,
    required super.children,
  }) : super(mainAxisSize: MainAxisSize.min);
  final int? focused;
  @override
  _RenderFocusPaintRow createRenderObject(BuildContext context) =>
      _RenderFocusPaintRow(
        focused,
        spacing: spacing,
        textDirection: Directionality.of(context),
      );
  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderFocusPaintRow renderObject,
  ) {
    super.updateRenderObject(context, renderObject);
    renderObject.focused = focused;
  }
}

class _RenderFocusPaintRow extends RenderFlex {
  _RenderFocusPaintRow(
    this._focused, {
    required super.spacing,
    required super.textDirection,
  }) : super(direction: Axis.horizontal, mainAxisSize: MainAxisSize.min);
  int? _focused;
  set focused(int? value) {
    if (_focused != value) {
      _focused = value;
      markNeedsPaint();
    }
  }

  @override
  void defaultPaint(PaintingContext context, Offset offset) {
    RenderBox? focusedChild;
    var child = firstChild;
    for (var index = 0; child != null; index++) {
      if (index == _focused) {
        focusedChild = child;
      } else {
        context.paintChild(
          child,
          offset + (child.parentData! as FlexParentData).offset,
        );
      }
      child = childAfter(child);
    }
    if (focusedChild != null) {
      context.paintChild(
        focusedChild,
        offset + (focusedChild.parentData! as FlexParentData).offset,
      );
    }
  }
}
