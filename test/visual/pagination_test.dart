import 'package:alchemist/alchemist.dart';
import 'package:cat_tinder/ui/widgets/assets/app_icon.dart';

import '../../widgetbook/ui/widgets/application/pagination/sheet.dart';
import '../internal/visual_helpers.dart';

void main() {
  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    AlchemistConfig.runWithConfig(
      config: visualTestConfig(dark: dark),
      run: () => goldenTest(
        'Pagination grouped variants ($mode)',
        fileName: 'ui/widgets/application/pagination/$mode/variants',
        tags: ['visual'],
        builder: () => const PaginationSheet(),
        pumpBeforeTest: (tester) async {
          await tester.runAsync(
            () => AppIcon.precache([
              'arrow-left',
              'arrow-right',
              'chevron-left',
              'chevron-right',
              'chevrons-left',
              'chevrons-right',
              'chevron-down',
            ]),
          );
          await settleAnimations(tester);
        },
      ),
    );
  }
}
