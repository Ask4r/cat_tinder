import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cat_tinder/state/discovery.dart';
import 'package:cat_tinder/ui/widgets/assets/app_icon.dart';
import 'package:cat_tinder/ui/widgets/internal/selection_area.dart';
import 'package:cat_tinder/ui/widgets/internal/selection_foreground.dart';

import 'package:cat_tinder/ui/theme.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'application_layout.dart' show ApplicationFrame, ApplicationLayout;

/// Application header with desktop and mobile sizing.
class ApplicationHeader extends StatelessWidget {
  const ApplicationHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final desktop =
        MediaQuery.sizeOf(context).width >= ApplicationLayout.desktopBreakpoint;
    return Container(
      constraints: BoxConstraints(minHeight: desktop ? 64 : 56),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: context.ui.colors.borderSecondary),
        ),
      ),
      child: ApplicationFrame(
        padding: EdgeInsets.only(
          left: ApplicationLayout.containerPadding(context),
          right: desktop ? context.ui.space(8) : context.ui.space(3),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: desktop ? context.ui.space(4) : context.ui.space(3),
          ),
          child: Row(
            children: [
              SvgPicture.asset(
                'assets/icons/app-logo.svg',
                width: 24,
                height: 24,
                excludeFromSemantics: true,
                colorMapper: _BrandColors(context.ui.colors),
              ),
              SizedBox(width: context.ui.space(2)),
              Expanded(
                child: AppSelectionArea(
                  child: SelectionForeground(
                    child: Text(
                      'Cat tinder',
                      style: context.ui.text.textXl.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: context.ui.space(4)),
              const Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  heightFactor: 1,
                  child: _SessionLikes(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SessionLikes extends ConsumerWidget {
  const _SessionLikes();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(
      discoveryProvider.select((state) => state.sessionLikes),
    );
    final label = '$count ${count == 1 ? 'like' : 'likes'}';
    final ui = context.ui;
    return Semantics(
      identifier: 'like_counter',
      label: '$label this session',
      container: true,
      liveRegion: true,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: ui.space(1),
        children: [
          _LikeHeart(count: count),
          Flexible(
            child: AppSelectionArea(
              child: SelectionForeground(
                child: Text(
                  label,
                  style: ui.text.textSm.copyWith(
                    fontWeight: FontWeight.w500,
                    color: ui.colors.textTertiary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Feedback belongs to the header, not the shared icon or session state.
class _LikeHeart extends StatefulWidget {
  const _LikeHeart({required this.count});
  final int count;

  @override
  State<_LikeHeart> createState() => _LikeHeartState();
}

class _LikeHeartState extends State<_LikeHeart>
    with SingleTickerProviderStateMixin {
  late final _highlight = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  @override
  void didUpdateWidget(_LikeHeart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.count > oldWidget.count) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _highlight.value = 0;
      } else {
        _highlight.reverse(from: 1);
      }
    }
  }

  @override
  void dispose() {
    _highlight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _highlight,
    child: AppIcon(
      'heart-filled',
      size: 12,
      color: context.ui.colors.fgBrandPrimary,
    ),
    builder: (context, child) {
      final colors = context.ui.colors;
      return Transform.scale(
        scale: 1 + .2 * _highlight.value,
        child: Stack(
          children: [
            AppIcon(
              'heart',
              size: 12,
              color: Color.lerp(
                colors.fgQuaternary,
                colors.fgBrandPrimary,
                _highlight.value,
              ),
            ),
            Opacity(opacity: _highlight.value, child: child),
          ],
        ),
      );
    },
  );
}

class _BrandColors extends ColorMapper {
  const _BrandColors(this.colors);
  final UiColors colors;

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) => switch (color.toARGB32()) {
    0xFFFBBF24 => colors.brand400,
    0xFFD97706 => colors.brand600,
    0xFFF59E0B => colors.brand500,
    0xFFFDE68A => colors.brand200,
    0xFF92400E => colors.brand800,
    _ => color,
  };

  @override
  bool operator ==(Object other) =>
      other is _BrandColors && colors == other.colors;

  @override
  int get hashCode => colors.hashCode;
}
