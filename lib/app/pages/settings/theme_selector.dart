import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:cat_tinder/state/appearance.dart';
import 'package:cat_tinder/ui/theme.dart';
import 'package:cat_tinder/ui/widgets/internal/tab_scroll_view.dart';
import 'package:cat_tinder/ui/widgets/internal/pointer_feedback.dart';
import 'package:cat_tinder/ui/widgets/internal/delegating_ripple_factory.dart';
import 'package:cat_tinder/ui/widgets/internal/focus_ring.dart';

import 'theme_preview.dart';

/// Illustrated appearance choices; preference ownership stays with the caller.
class ThemeSelector extends StatelessWidget {
  const ThemeSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.padding = EdgeInsets.zero,
  });
  final Appearance value;
  final ValueChanged<Appearance> onChanged;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    behavior: ScrollConfiguration.of(context).copyWith(
      dragDevices: {
        ...ScrollConfiguration.of(context).dragDevices,
        PointerDeviceKind.mouse,
      },
    ),
    child: TabScrollView(
      decorationOutset: 4,
      child: Padding(
        padding: padding,
        child: Row(
          spacing: context.ui.space(6),
          children: [
            for (final appearance in const [
              Appearance.system,
              Appearance.light,
              Appearance.dark,
            ])
              SelectedTabReveal(
                selected: appearance == value,
                child: _ThemeOption(
                  appearance: appearance,
                  selected: appearance == value,
                  onPressed: () {
                    if (appearance != value) onChanged(appearance);
                  },
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _ThemeOption extends StatefulWidget {
  const _ThemeOption({
    required this.appearance,
    required this.selected,
    required this.onPressed,
  });
  final Appearance appearance;
  final bool selected;
  final VoidCallback onPressed;

  @override
  State<_ThemeOption> createState() => _ThemeOptionState();
}

class _ThemeOptionState extends State<_ThemeOption> {
  final _states = WidgetStatesController();
  final _pointer = PointerFeedback();
  Color _ink = Colors.transparent;
  late final _ripple = DelegatingRippleFactory(
    resolveFactory: () => _pointer.kind == PointerDeviceKind.mouse
        ? NoSplash.splashFactory
        : _ThemeRippleFactory(() => _ink),
    resolveColor: (_) => _ink,
  );

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    _ink = ui.colors.bgBrandSolid.withValues(alpha: .12);
    final label = switch (widget.appearance) {
      Appearance.system => 'System',
      Appearance.light => 'Light',
      Appearance.dark => 'Dark',
    };
    return SizedBox(
      width: 200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: ui.space(3),
        children: [
          Semantics(
            label: label,
            selected: widget.selected,
            inMutuallyExclusiveGroup: true,
            child: _pointer.wrap(
              ValueListenableBuilder<Set<WidgetState>>(
                valueListenable: _states,
                child: SizedBox(
                  width: 200,
                  height: 132,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(ui.radii.lg),
                    child: ThemePreview(appearance: widget.appearance),
                  ),
                ),
                builder: (context, states, preview) => Stack(
                  children: [
                    preview!,
                    Positioned.fill(
                      child: TextButton(
                        statesController: _states,
                        onPressed: widget.onPressed,
                        style: ButtonStyle(
                          animationDuration: Duration.zero,
                          padding: const WidgetStatePropertyAll(
                            EdgeInsets.zero,
                          ),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          splashFactory: _ripple,
                          backgroundColor: const WidgetStatePropertyAll(
                            Colors.transparent,
                          ),
                          overlayColor: WidgetStateProperty.resolveWith(
                            (states) => states.contains(WidgetState.hovered)
                                ? _ink
                                : Colors.transparent,
                          ),
                          shape: WidgetStatePropertyAll(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(ui.radii.lg),
                            ),
                          ),
                          side: WidgetStatePropertyAll(
                            BorderSide(
                              color: widget.selected
                                  ? ui.colors.bgBrandSolid
                                  : ui.colors.borderSecondary,
                              width: widget.selected ? 2 : 1,
                            ),
                          ),
                        ),
                        child: widget.selected
                            ? Align(
                                alignment: Alignment.bottomLeft,
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    left: 8,
                                    bottom: 8,
                                  ),
                                  child: Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: ui.colors.bgBrandSolid,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: ui.colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                    Positioned.fill(
                      child: FocusRing(
                        visible: states.contains(WidgetState.focused),
                        radius: ui.radii.lg,
                        color: ui.colors.focusRing,
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 100),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Text(
            label,
            style: ui.text.textSm.copyWith(
              color: ui.colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// InkWell stops recoloring a splash after release. Resolve the live theme color
// without changing InkRipple's expansion, opacity animation or disposal.
class _ThemeRippleFactory extends InteractiveInkFeatureFactory {
  const _ThemeRippleFactory(this.resolveColor);
  final ValueGetter<Color> resolveColor;

  @override
  InteractiveInkFeature create({
    required MaterialInkController controller,
    required RenderBox referenceBox,
    required Offset position,
    required Color color,
    required TextDirection textDirection,
    bool containedInkWell = false,
    RectCallback? rectCallback,
    BorderRadius? borderRadius,
    ShapeBorder? customBorder,
    double? radius,
    VoidCallback? onRemoved,
  }) {
    return _ThemeInkRipple(
      resolveColor: resolveColor,
      controller: controller,
      referenceBox: referenceBox,
      position: position,
      color: color,
      textDirection: textDirection,
      containedInkWell: containedInkWell,
      rectCallback: rectCallback,
      borderRadius: borderRadius,
      customBorder: customBorder,
      radius: radius,
      onRemoved: onRemoved,
    );
  }
}

class _ThemeInkRipple extends InkRipple {
  _ThemeInkRipple({
    required this.resolveColor,
    required super.controller,
    required super.referenceBox,
    required super.position,
    required super.color,
    required super.textDirection,
    super.containedInkWell,
    super.rectCallback,
    super.borderRadius,
    super.customBorder,
    super.radius,
    super.onRemoved,
  });

  final ValueGetter<Color> resolveColor;

  @override
  Color get color => resolveColor();
}
