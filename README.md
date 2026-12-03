# Cat tinder

A Flutter application under development for discovering cat images, sending Like/Dislike votes, and exploring breed information using TheCatAPI.

## Current status

The first development slice implements discovery: a prefetched image queue, Like/Dislike buttons and swipes, independent vote submission, and content/image recovery. Settings supports persisted Light/Dark/System appearance and Metric/Imperial measurements; root tabs retain views and scroll positions, crossfade, and participate in browser/platform history. Ready photographs and View breed details open full discovery-origin information with the captured image. Back restores the same undecided card. Breeds shows the alphabetical catalog in six-card pages, with independent photograph recovery and shared catalog-origin details. Returning restores the selected catalog page and scroll position. The app header shows accepted Like votes for the current session.

The current [Widgetbook scope](widgetbook/README.md) is complete, with selected component sheets, playgrounds and screenshot tests. Discovery-origin details, the breed catalog and catalog-origin details are implemented. Application-wide usability is the next planned slice; full-application acceptance and delivery remain pending.

Platform launcher icons, titles, descriptions and startup branding use the new Cat tinder icon. Icon and splash assets are generated with the development packages `icons_launcher` and `flutter_native_splash`. See [branding assets and regeneration](assets/branding/README.md). Release acceptance and publication remain pending.

See [implementation decisions and verification evidence](openspec/changes/define-product-baseline/discovery-implementation.md).

## Specifications and decisions

- [Scope and assignment decisions](openspec/changes/define-product-baseline/proposal.md)
- [User flows, ownership, structure, toolchain, and remaining decisions](openspec/changes/define-product-baseline/design.md)
- [Discovery and voting](openspec/changes/define-product-baseline/specs/cat-discovery/spec.md)
- [Breed information](openspec/changes/define-product-baseline/specs/breed-information/spec.md)
- [Navigation](openspec/changes/define-product-baseline/specs/app-navigation/spec.md)
- [Content recovery](openspec/changes/define-product-baseline/specs/content-recovery/spec.md)
- [Project-structure quality gates](openspec/changes/define-product-baseline/structure-gates.md)
- [Feature-focused development plan](openspec/changes/define-product-baseline/tasks.md)

The selected stack is Flutter, Cached Query for remote query lifecycle, Riverpod for application state, Dio for HTTP, and Navigator for navigation. There is no DI layer. The selected dependencies are resolved in pubspec.lock.

The header counter starts at zero for each app session and increments once per accepted Like button/swipe action. It survives tab changes, details and recovery, resets on a fresh launch/browser reload, and does not wait for the API vote response. Dislike, skip, retry and duplicate activation of an already-decided encounter do not change it. No account, vote-history retrieval or persistent counter is used.

## References

- [Assignment](https://georgfed.github.io/hse-flutter-course/assignments/hw1.html)
- [Figma Application section](https://www.figma.com/design/acHPvZOOHJwYz12WXSZRQa/Cat-tinder?node-id=33-1843)
- [TheCatAPI reference](https://docs.thecatapi.com/reference)

GitHub Actions setup and release instructions are documented in [docs/releases.md](docs/releases.md). Published APK links, final acceptance evidence, screenshots, and the user-authored explanation remain delivery work. This README describes the current implementation, not a completed submission.

## Run discovery

Copy the configuration template, then fill in `CAT_API_KEY` in your local `config.json`:

```sh
cp config.example.json config.json
# Edit config.json, then run:
flutter run --dart-define-from-file=config.json
```

Both configuration values are supplied at build time through `--dart-define-from-file` and read with `String.fromEnvironment`. The example supplies the service URL; application code has no fallback URL or API key. The service URL must use HTTPS. Without configuration, the app shows a configuration recovery state. `config.json` is ignored by Git and is not bundled as an asset, but compiled values are still recoverable from the application. Configuration changes require rebuilding/restarting with the flag; hot reload does not update them.

An existing local `.env` is no longer read. Use `config.json` for subsequent runs.

```sh
dart format --output=none --set-exit-if-changed lib test widgetbook
flutter analyze --fatal-infos --fatal-warnings
flutter test --dart-define-from-file=config.test.json
flutter build apk --release --dart-define-from-file=config.json
```

An Android SDK is required for the APK build. The implementation evidence distinguishes successful checks from unavailable build/live-service verification.

Web photographs use Flutter’s HTML image loading strategy so CDN images can display without CORS permission for byte access. API calls still use Dio. Browser rendering requires manual verification; the earlier browser regression and its fixture were removed with the UI suites.

## Test scope

The automated suite covers rejection of missing API configuration, discovery queue/query/vote/recovery behavior, appearance and measurement preference persistence, partial breed data/query recovery, and catalog/representative-photograph query contracts. Run `flutter test --dart-define-from-file=config.test.json` without service dart-defines; the configuration test deliberately verifies the unconfigured build, not valid configuration parsing. The former per-issue UI suites were removed. The completed [Widgetbook and Alchemist scope](widgetbook/README.md) covers selected light/dark component sheets and native button hover, focus, mouse-press and touch-press captures. The catalog guide defines the representative coverage and intentional omissions; page-flow automation is outside this scope. Use manual UI/browser/device checks where relevant. Prefer a small set of meaningful contracts over one regression test per past issue; extend existing coverage instead of duplicating narrower scenarios.

Run the catalog with `flutter run -d chrome --target widgetbook/main.dart`. Run application-contract tests with `flutter test --dart-define-from-file=config.test.json --exclude-tags visual`, and Linux screenshots on Ubuntu with `flutter test --dart-define-from-file=config.test.json test/visual`. The default `flutter test --dart-define-from-file=config.test.json` runs both on Ubuntu Linux. No API configuration is needed for the catalog.

## Automated validation and draft APK releases

See [GitHub Actions and release setup](docs/releases.md) for the Ubuntu-only CI, manual Linux golden-update and version-bump PRs, signed draft APK releases, and required GitHub secrets/settings. Releases remain drafts until the generated APK is manually tested and published.
