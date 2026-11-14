import 'package:flutter/material.dart';

/// Scroll tab content while preserving decorations at its visible ends.
class TabScrollView extends StatelessWidget {
  const TabScrollView({
    super.key,
    required this.child,
    required this.decorationOutset,
  });

  final Widget child;
  final double decorationOutset;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    clipBehavior: Clip.none,
    scrollDirection: Axis.horizontal,
    child: Builder(
      builder: (context) => ClipRect(
        clipper: _TabViewportClipper(
          Scrollable.of(context).position,
          decorationOutset: decorationOutset,
        ),
        child: child,
      ),
    ),
  );
}

/// Reveal only within the tab strip, without moving the owning page.
class SelectedTabReveal extends StatefulWidget {
  const SelectedTabReveal({
    super.key,
    required this.selected,
    required this.child,
  });
  final bool selected;
  final Widget child;

  @override
  State<SelectedTabReveal> createState() => _SelectedTabRevealState();
}

class _SelectedTabRevealState extends State<SelectedTabReveal> {
  bool _scheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.sizeOf(context);
    MediaQuery.textScalerOf(context);
    _revealAfterLayout();
  }

  @override
  void didUpdateWidget(SelectedTabReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != oldWidget.selected) _revealAfterLayout();
  }

  void _revealAfterLayout() {
    if (!widget.selected || _scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted || !widget.selected) return;
      final position = Scrollable.maybeOf(
        context,
        axis: Axis.horizontal,
      )?.position;
      final target = context.findRenderObject();
      if (position == null || target == null) return;
      // Native policies move only when the corresponding edge is hidden.
      position.ensureVisible(
        target,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
      position.ensureVisible(
        target,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// Paint-only clearance: no padding, extra scroll extent or scroll controller.
// At a scrolled edge content stays clipped; at a content end decorations can
// extend past the viewport. The 4px minimum matches TabButton's focus outline.
class _TabViewportClipper extends CustomClipper<Rect> {
  _TabViewportClipper(this.position, {required this.decorationOutset})
    : super(reclip: position);

  final ScrollPosition position;
  final double decorationOutset;

  @override
  Rect getClip(Size size) {
    if (!position.hasContentDimensions) {
      return (Offset.zero & size).inflate(decorationOutset);
    }
    final reversed = position.axisDirection == AxisDirection.left;
    final start = reversed
        ? size.width - position.viewportDimension - position.pixels
        : position.pixels;
    final end = start + position.viewportDimension;
    return Rect.fromLTRB(
      start <= 0 ? -decorationOutset : start,
      -decorationOutset,
      end >= size.width ? size.width + decorationOutset : end,
      size.height + decorationOutset,
    );
  }

  @override
  Rect getApproximateClipRect(Size size) => getClip(size);

  @override
  // Viewport dimensions can change without notifying scroll listeners.
  bool shouldReclip(_TabViewportClipper oldClipper) => true;
}
