import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../theme.dart';

/// Repaints selected glyphs without changing native selection or text layout.
/// Wrap a plain Text inside an existing SelectionArea; rich text and fade
/// overflow are intentionally unsupported.
class SelectionForeground extends StatefulWidget {
  const SelectionForeground({super.key, required this.child});
  final Text child;
  @override
  State<SelectionForeground> createState() => _SelectionForegroundState();
}

class _SelectionForegroundState extends State<SelectionForeground> {
  final notifier = SelectionListenerNotifier();
  @override
  void dispose() {
    notifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    assert(widget.child.data != null);
    assert(widget.child.overflow != TextOverflow.fade);
    return SelectionListener(
      selectionNotifier: notifier,
      child: _PaintSelection(
        notifier: notifier,
        color: context.ui.colors.textWhite,
        child: widget.child,
      ),
    );
  }
}

class _PaintSelection extends SingleChildRenderObjectWidget {
  const _PaintSelection({
    required this.notifier,
    required this.color,
    required super.child,
  });
  final Color color;
  final SelectionListenerNotifier notifier;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _SelectionPaint(notifier, color);

  @override
  void updateRenderObject(BuildContext context, _SelectionPaint renderObject) {
    renderObject.color = color;
  }
}

class _SelectionPaint extends RenderProxyBox {
  _SelectionPaint(this.notifier, this._color);
  Color _color;
  set color(Color value) {
    if (_color == value) return;
    _color = value;
    markNeedsPaint();
  }

  final SelectionListenerNotifier notifier;
  final painter = TextPainter();
  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    notifier.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    notifier.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void dispose() {
    painter.dispose();
    super.dispose();
  }

  RenderParagraph? _paragraph(RenderObject node) {
    if (node is RenderParagraph) return node;
    RenderParagraph? result;
    node.visitChildren((child) {
      result ??= _paragraph(child);
    });
    return result;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    if (!notifier.registered) return;
    final range = notifier.selection.range;
    if (range == null || range.startOffset == range.endOffset) return;
    final paragraph = _paragraph(child!);
    if (paragraph == null) return;
    final span = paragraph.text as TextSpan;
    // Keep the actual selectable paragraph and its span tree untouched.
    painter
      ..text = TextSpan(
        text: span.toPlainText(),
        style: span.style?.copyWith(color: _color),
      )
      ..textAlign = paragraph.textAlign
      ..textDirection = paragraph.textDirection
      ..textScaler = paragraph.textScaler
      ..strutStyle = paragraph.strutStyle
      ..maxLines = paragraph.maxLines
      ..ellipsis = paragraph.overflow == TextOverflow.ellipsis ? '\u2026' : null
      ..locale = paragraph.locale
      ..textWidthBasis = paragraph.textWidthBasis
      ..textHeightBehavior = paragraph.textHeightBehavior;
    painter.layout(
      minWidth: paragraph.constraints.minWidth,
      maxWidth:
          paragraph.softWrap || paragraph.overflow == TextOverflow.ellipsis
          ? paragraph.constraints.maxWidth
          : double.infinity,
    );
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(
        baseOffset: range.startOffset,
        extentOffset: range.endOffset,
      ),
    );
    final localOffset = MatrixUtils.transformPoint(
      paragraph.getTransformTo(this),
      Offset.zero,
    );
    final origin = offset + localOffset;
    final clip = Path();
    for (final box in boxes) {
      clip.addRect(box.toRect().shift(origin));
    }
    context.canvas.save();
    context.canvas.clipPath(clip);
    if (paragraph.overflow != TextOverflow.visible) {
      context.canvas.clipRect(origin & paragraph.size);
    }
    painter.paint(context.canvas, origin);
    context.canvas.restore();
  }
}
