import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cat_tinder/state/appearance.dart';
import 'package:cat_tinder/ui/theme.dart';

/// Figma's fixed-size miniature app illustration, independent of the live theme.
class ThemePreview extends StatelessWidget {
  const ThemePreview({super.key, required this.appearance});
  final Appearance appearance;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Stack(
      children: [
        _PreviewSurface(dark: appearance == Appearance.dark),
        if (appearance == Appearance.system)
          Positioned(
            right: 0,
            top: 0,
            child: ClipRect(
              child: Align(
                alignment: Alignment.centerRight,
                widthFactor: .5,
                child: const _PreviewSurface(dark: true),
              ),
            ),
          ),
      ],
    ),
  );
}

class _PreviewSurface extends StatelessWidget {
  const _PreviewSurface({required this.dark});
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final c = context.ui.colors;
    return SizedBox(
      width: 200,
      height: 132,
      child: ColoredBox(
        color: dark ? c.neutral900 : c.neutral50,
        child: Stack(
          children: [
            _block(0, 0, 200, 16, dark ? c.neutral800 : c.white),
            _block(8, 5, 6, 6, c.bgBrandSolid, 2),
            _block(18, 6, 30, 3, dark ? c.neutral300 : c.neutral600, 1),
            _block(8, 22, 80, 3, dark ? c.neutral700 : c.neutral300, 1),
            _block(8, 28, 16, 2, c.bgBrandSolid, 1),
            _block(60, 37, 80, 87, dark ? c.neutral800 : c.white, 4),
            _block(64, 41, 72, 55, dark ? c.neutral800 : c.neutral100, 2),
            Positioned(
              left: 64,
              top: 41,
              width: 72,
              height: 55,
              child: SvgPicture.asset(
                'assets/illustrations/theme-landscape-${dark ? 'dark' : 'light'}.svg',
              ),
            ),
            _block(65, 102, 38.4, 3, dark ? c.neutral300 : c.neutral600, 1),
            _block(65, 110, 33, 8, dark ? c.neutral700 : c.neutral200, 2),
            _block(102, 110, 33, 8, c.bgBrandSolid, 2),
          ],
        ),
      ),
    );
  }
}

Widget _block(
  double x,
  double y,
  double width,
  double height,
  Color color, [
  double radius = 0,
]) => Positioned(
  left: x,
  top: y,
  width: width,
  height: height,
  child: DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
    ),
  ),
);
