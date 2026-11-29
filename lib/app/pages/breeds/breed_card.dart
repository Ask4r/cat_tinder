import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:cat_tinder/api/breeds/breed.dart';
import 'package:cat_tinder/ui/theme.dart';
import 'package:cat_tinder/ui/widgets/base/app_button.dart';
import 'package:cat_tinder/ui/widgets/internal/selection_area.dart';
import 'package:cat_tinder/ui/widgets/internal/selection_foreground.dart';
import 'package:cat_tinder/ui/widgets/internal/pointer_feedback.dart';
import 'package:cat_tinder/ui/widgets/internal/delegating_ripple_factory.dart';

import '../../layouts/application_layout.dart';
import '../../widgets/breed_photograph.dart';

class BreedCard extends StatefulWidget {
  const BreedCard({
    super.key,
    required this.breed,
    required this.onOpen,
    this.onPhotographReady,
  });
  final Breed breed;
  final VoidCallback onOpen;
  final ValueChanged<ImageProvider>? onPhotographReady;

  @override
  State<BreedCard> createState() => _BreedCardState();
}

class _BreedCardState extends State<BreedCard> {
  final _pointerFeedback = PointerFeedback();

  @override
  Widget build(BuildContext context) {
    final breed = widget.breed;
    final onOpen = widget.onOpen;
    final ui = context.ui;
    final desktop =
        MediaQuery.sizeOf(context).width >= ApplicationLayout.desktopBreakpoint;
    final traits =
        breed.temperament
            ?.split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .take(3)
            .toList() ??
        [];
    final overview = [
      breed.origin ?? 'Origin not provided',
      breed.lifeSpan == null
          ? 'Life span not provided'
          : '${breed.lifeSpan} year lifespan',
    ].join(' · ');
    final radius = BorderRadius.circular(ui.radii.xxl);
    return _pointerFeedback.wrap(
      Material(
        color: ui.colors.bgPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: ui.colors.borderSecondary),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          borderRadius: radius,
          hoverDuration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 100),
          hoverColor: ui.colors.bgPrimaryHover,
          highlightColor: Colors.transparent,
          splashColor: ui.colors.bgPrimaryHover,
          splashFactory: DelegatingRippleFactory(
            resolveFactory: () =>
                _pointerFeedback.kind == PointerDeviceKind.mouse
                ? NoSplash.splashFactory
                : InkRipple.splashFactory,
          ),
          child: Padding(
            padding: const EdgeInsets.all(1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BreedPhotograph(
                  breed: breed,
                  card: true,
                  onReady: widget.onPhotographReady,
                ),
                Padding(
                  padding: EdgeInsets.all(ui.space(desktop ? 6 : 5)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: ui.space(5),
                    children: [
                      AppSelectionArea(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: ui.space(1),
                          children: [
                            SelectionForeground(
                              child: Text(
                                breed.name,
                                style: ui.text.textXl.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            SelectionForeground(
                              child: Text(
                                overview,
                                style: ui.text.textSm.copyWith(
                                  color: ui.colors.textTertiary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (traits.isNotEmpty)
                        Wrap(
                          spacing: ui.space(1.5),
                          runSpacing: ui.space(1.5),
                          children: [
                            for (final trait in traits) BreedTag(trait),
                          ],
                        ),
                      AppButton(
                        label: 'View breed details',
                        trailingIcon: 'arrow-right',
                        hierarchy: AppButtonHierarchy.linkColor,
                        size: AppButtonSize.sm,
                        onPressed: onOpen,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The catalog's compact labels for the total and supplied temperament traits.
class BreedTag extends StatelessWidget {
  const BreedTag(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ui.colors.bgSecondary,
        border: Border.all(color: ui.colors.borderSecondary),
        borderRadius: BorderRadius.circular(ui.radii.full),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: ui.space(2),
          vertical: ui.space(.5),
        ),
        child: AppSelectionArea(
          child: SelectionForeground(
            child: Text(
              label,
              style: ui.text.textXs.copyWith(
                color: ui.colors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
