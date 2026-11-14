import 'package:flutter/material.dart';
import 'package:cat_tinder/ui/theme.dart';
import 'package:cat_tinder/ui/widgets/application/horizontal_tabs.dart';

import 'application_header.dart';
import 'application_layout.dart';

/// Shared chrome for retained root views and contextual routes.
class ApplicationPage extends StatelessWidget {
  const ApplicationPage({
    super.key,
    this.selected,
    this.onSelected,
    required this.scrollKey,
    required this.child,
    this.contentKey,
  }) : assert((selected == null) == (onSelected == null));
  final String? selected;
  final ValueChanged<String>? onSelected;
  final String scrollKey;
  final Widget child;
  final Key? contentKey;
  @override
  Widget build(BuildContext context) {
    final desktop =
        MediaQuery.sizeOf(context).width >= ApplicationLayout.desktopBreakpoint;
    return Scaffold(
      backgroundColor: context.ui.colors.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            const ApplicationHeader(),
            Expanded(
              child: Overlay.wrap(
                child: SingleChildScrollView(
                  key: PageStorageKey(scrollKey),
                  primary: false,
                  padding: EdgeInsets.only(
                    top: desktop ? context.ui.space(8) : context.ui.space(6),
                    bottom: context.ui.space(12),
                  ),
                  child: ApplicationFrame(
                    key: contentKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (selected != null) ...[
                          HorizontalTabs<String>(
                            tooltipViewportPadding: EdgeInsets.all(
                              ApplicationLayout.containerPadding(context),
                            ),
                            tooltipViewportMaxWidth: ApplicationLayout.maxWidth,
                            value: selected!,
                            items: const [
                              TabItem(value: 'discover', label: 'Discover'),
                              TabItem(
                                value: 'breeds',
                                label: 'Breeds',
                                enabled: false,
                                tooltip: 'Breed browsing is not available yet.',
                                semanticIdentifier: 'breeds_tab',
                              ),
                              TabItem(
                                value: 'settings',
                                label: 'Settings',
                                semanticIdentifier: 'settings_tab',
                              ),
                            ],
                            onChanged: onSelected,
                          ),
                          SizedBox(height: context.ui.space(6)),
                        ],
                        child,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
