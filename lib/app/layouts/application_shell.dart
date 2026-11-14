import 'package:flutter/material.dart';

import '../pages/settings/settings_page.dart';
import '../pages/discover/discover_page.dart';

import 'package:cat_tinder/state/discovery.dart';

import 'application_page.dart';

class ApplicationShell extends StatefulWidget {
  const ApplicationShell({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.onDetails,
  });
  final String selected;
  final ValueChanged<Encounter> onDetails;
  final ValueChanged<String> onSelected;

  @override
  State<ApplicationShell> createState() => _ApplicationShellState();
}

class _ApplicationShellState extends State<ApplicationShell> {
  // Preserve the strip and retained views when Flutter recreates the keyed
  // scrollable to restore the selected tab's PageStorage position.
  final _contentKey = GlobalKey();

  @override
  Widget build(BuildContext context) => ApplicationPage(
    selected: widget.selected,
    onSelected: widget.onSelected,
    scrollKey: 'application-scroll-${widget.selected}',
    contentKey: _contentKey,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        _TabView(
          active: widget.selected == 'discover',
          child: DiscoverPage(onDetails: widget.onDetails),
        ),
        _TabView(
          active: widget.selected == 'settings',
          child: const SettingsPage(),
        ),
      ],
    ),
  );
}

class _TabView extends StatelessWidget {
  const _TabView({required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: active ? 1 : 0, end: active ? 1 : 0),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200),
    curve: Curves.easeInOut,
    builder: (context, opacity, child) => Offstage(
      offstage: !active && opacity == 0,
      child: Opacity(opacity: opacity, child: child),
    ),
    child: IgnorePointer(
      ignoring: !active,
      child: ExcludeSemantics(
        excluding: !active,
        child: ExcludeFocus(
          excluding: !active,
          child: TickerMode(enabled: active, child: child),
        ),
      ),
    ),
  );
}
